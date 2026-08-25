import '../models/child.dart';
import '../models/chore.dart';

class FamilyPairing {
  const FamilyPairing({
    required this.householdId,
    required this.pairCode,
    this.role = 'parent',
    this.childId,
  });

  final String householdId;
  final String pairCode;
  final String role;
  final String? childId;
}

class FamilySnapshot {
  const FamilySnapshot({required this.children, required this.chores});

  final List<Child> children;
  final List<Chore> chores;
}

class FamilyCloud {
  FamilyCloud._();

  static bool get isReady => true;
  static bool get messagingSupported => false;

  static Future<void> initialize() async {}

  static Future<void> registerToken(String householdId) async {}

  static Future<FamilyPairing> createHousehold() async {
    throw UnsupportedError('Family push alerts need the Android or iOS app.');
  }

  static Future<List<Child>> previewFamily(String pairCode) async {
    throw UnsupportedError('Family push alerts need the Android or iOS app.');
  }

  static Future<FamilyPairing> joinHousehold({
    required String pairCode,
    required String role,
    String? childId,
  }) async {
    throw UnsupportedError('Family push alerts need the Android or iOS app.');
  }

  static Future<void> upsertChildren(String householdId, List<Child> children) async {}

  static Future<void> upsertChore(String householdId, Chore chore) async {}

  static Future<FamilySnapshot?> getFamily(String householdId) async => null;

  static Future<void> notifyChild({
    required String householdId,
    required String childId,
    required String title,
    required String body,
  }) async {}

  static Future<void> completeChoreRemote({
    required String householdId,
    required String choreId,
    required String childId,
    required String childName,
    required String choreTitle,
    required DateTime completedAt,
  }) async {}
}
