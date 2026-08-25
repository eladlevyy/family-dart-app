const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { setGlobalOptions } = require("firebase-functions/v2");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

setGlobalOptions({ region: "us-central1", maxInstances: 10 });
initializeApp();

const db = getFirestore();

function requireAuth(request) {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in required");
  }
  return request.auth.uid;
}

function randomCode() {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let code = "";
  for (let i = 0; i < 6; i += 1) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

async function requireMember(householdId, uid) {
  const snap = await db
    .collection("households")
    .doc(householdId)
    .collection("members")
    .doc(uid)
    .get();
  if (!snap.exists) {
    throw new HttpsError("permission-denied", "Not in this family");
  }
  return snap.data();
}

async function sendToMembers(householdId, predicate, title, body) {
  const members = await db
    .collection("households")
    .doc(householdId)
    .collection("members")
    .get();
  const tokens = [];
  members.forEach((doc) => {
    const data = doc.data();
    if (data.token && predicate(data)) {
      tokens.push(data.token);
    }
  });
  if (tokens.length === 0) {
    return { sent: 0 };
  }
  const result = await getMessaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: { title, body },
    android: { priority: "high" },
    apns: { payload: { aps: { sound: "default" } } },
  });
  return { sent: result.successCount };
}

exports.createHousehold = onCall(async (request) => {
  const uid = requireAuth(request);
  let householdId = "";
  let pairCode = "";
  for (let attempt = 0; attempt < 5; attempt += 1) {
    pairCode = randomCode();
    const householdRef = db.collection("households").doc();
    const codeRef = db.collection("pairCodes").doc(pairCode);
    try {
      await db.runTransaction(async (tx) => {
        const existing = await tx.get(codeRef);
        if (existing.exists) {
          throw new Error("retry");
        }
        tx.set(householdRef, {
          pairCode,
          createdAt: FieldValue.serverTimestamp(),
          createdBy: uid,
        });
        tx.set(codeRef, { householdId: householdRef.id });
        tx.set(householdRef.collection("members").doc(uid), {
          role: "parent",
          childId: null,
          token: null,
          joinedAt: FieldValue.serverTimestamp(),
        });
      });
      householdId = householdRef.id;
      break;
    } catch (error) {
      if (attempt === 4) {
        throw new HttpsError("internal", "Could not create a family code");
      }
    }
  }
  return { householdId, pairCode };
});

exports.joinHousehold = onCall(async (request) => {
  const uid = requireAuth(request);
  const pairCode = String(request.data.pairCode || "")
    .toUpperCase()
    .replace(/\s/g, "");
  const role = request.data.role === "child" ? "child" : "parent";
  const childId =
    role === "child" ? String(request.data.childId || "") : null;
  if (!pairCode) {
    throw new HttpsError("invalid-argument", "Family code required");
  }
  if (role === "child" && !childId) {
    throw new HttpsError("invalid-argument", "Choose which child this phone is");
  }
  const codeSnap = await db.collection("pairCodes").doc(pairCode).get();
  if (!codeSnap.exists) {
    throw new HttpsError("not-found", "Unknown family code");
  }
  const householdId = codeSnap.data().householdId;
  await db
    .collection("households")
    .doc(householdId)
    .collection("members")
    .doc(uid)
    .set(
      {
        role,
        childId,
        joinedAt: FieldValue.serverTimestamp(),
      },
      { merge: true }
    );
  return { householdId, pairCode, role, childId };
});

exports.previewFamily = onCall(async (request) => {
  requireAuth(request);
  const pairCode = String(request.data.pairCode || "")
    .toUpperCase()
    .replace(/\s/g, "");
  if (!pairCode) {
    throw new HttpsError("invalid-argument", "Family code required");
  }
  const codeSnap = await db.collection("pairCodes").doc(pairCode).get();
  if (!codeSnap.exists) {
    throw new HttpsError("not-found", "Unknown family code");
  }
  const householdId = codeSnap.data().householdId;
  const childrenSnap = await db
    .collection("households")
    .doc(householdId)
    .collection("children")
    .get();
  return {
    householdId,
    children: childrenSnap.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    })),
  };
});

exports.registerToken = onCall(async (request) => {
  const uid = requireAuth(request);
  const householdId = String(request.data.householdId || "");
  const token = String(request.data.token || "");
  if (!householdId || !token) {
    throw new HttpsError("invalid-argument", "Missing household or token");
  }
  await requireMember(householdId, uid);
  await db
    .collection("households")
    .doc(householdId)
    .collection("members")
    .doc(uid)
    .update({
      token,
      tokenUpdatedAt: FieldValue.serverTimestamp(),
    });
  return { ok: true };
});

exports.upsertChildren = onCall(async (request) => {
  const uid = requireAuth(request);
  const householdId = String(request.data.householdId || "");
  const children = Array.isArray(request.data.children)
    ? request.data.children
    : [];
  const member = await requireMember(householdId, uid);
  if (member.role !== "parent") {
    throw new HttpsError("permission-denied", "Parents only");
  }
  const col = db.collection("households").doc(householdId).collection("children");
  const batch = db.batch();
  children.forEach((child) => {
    if (!child || !child.id) return;
    batch.set(col.doc(String(child.id)), child, { merge: true });
  });
  await batch.commit();
  return { ok: true };
});

exports.upsertChore = onCall(async (request) => {
  const uid = requireAuth(request);
  const householdId = String(request.data.householdId || "");
  const chore = request.data.chore;
  if (!chore || !chore.id) {
    throw new HttpsError("invalid-argument", "Chore required");
  }
  const member = await requireMember(householdId, uid);
  if (member.role !== "parent") {
    throw new HttpsError("permission-denied", "Parents only");
  }
  await db
    .collection("households")
    .doc(householdId)
    .collection("chores")
    .doc(String(chore.id))
    .set(chore, { merge: true });
  return { ok: true };
});

exports.getFamily = onCall(async (request) => {
  const uid = requireAuth(request);
  const householdId = String(request.data.householdId || "");
  await requireMember(householdId, uid);
  const [childrenSnap, choresSnap] = await Promise.all([
    db.collection("households").doc(householdId).collection("children").get(),
    db.collection("households").doc(householdId).collection("chores").get(),
  ]);
  return {
    children: childrenSnap.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
    chores: choresSnap.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
  };
});

exports.notifyChild = onCall(async (request) => {
  const uid = requireAuth(request);
  const householdId = String(request.data.householdId || "");
  const childId = String(request.data.childId || "");
  const title = String(request.data.title || "New chore");
  const body = String(request.data.body || "");
  const member = await requireMember(householdId, uid);
  if (member.role !== "parent") {
    throw new HttpsError("permission-denied", "Parents only");
  }
  return sendToMembers(
    householdId,
    (data) => data.role === "child" && data.childId === childId,
    title,
    body
  );
});

exports.notifyParents = onCall(async (request) => {
  const uid = requireAuth(request);
  const householdId = String(request.data.householdId || "");
  const title = String(request.data.title || "Chore done");
  const body = String(request.data.body || "");
  await requireMember(householdId, uid);
  return sendToMembers(
    householdId,
    (data) => data.role === "parent",
    title,
    body
  );
});

exports.completeChoreRemote = onCall(async (request) => {
  const uid = requireAuth(request);
  const householdId = String(request.data.householdId || "");
  const choreId = String(request.data.choreId || "");
  const childId = String(request.data.childId || "");
  const childName = String(request.data.childName || "A child");
  const choreTitle = String(request.data.choreTitle || "a chore");
  const completedAt = String(request.data.completedAt || new Date().toISOString());
  await requireMember(householdId, uid);
  const choreRef = db
    .collection("households")
    .doc(householdId)
    .collection("chores")
    .doc(choreId);
  await choreRef.set(
    {
      status: "completed",
      completedAt,
      completedBy: childId,
    },
    { merge: true }
  );
  const notify = await sendToMembers(
    householdId,
    (data) => data.role === "parent",
    "Chore done",
    `${childName} finished ${choreTitle}`
  );
  return notify;
});
