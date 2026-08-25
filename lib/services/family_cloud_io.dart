import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase_options.dart';
import '../models/child.dart';
import '../models/chore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
}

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

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static bool _tokenListenerAttached = false;
  static String _householdId = '';

  static bool get isReady => _initialized;
  static bool get messagingSupported =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      if (messagingSupported) {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );
        await _initLocalNotifications();
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        await FirebaseMessaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
        FirebaseMessaging.onMessage.listen(_showForeground);
      }
      _initialized = true;
    } catch (error, stack) {
      debugPrint('FamilyCloud init skipped: $error\n$stack');
    }
  }

  static Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );
    const channel = AndroidNotificationChannel(
      'kids_chores',
      'Kids Chores',
      description: 'New chores and completed chores',
      importance: Importance.high,
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'] ?? 'Kids Chores';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    await _local.show(
      id: message.hashCode,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'kids_chores',
          'Kids Chores',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static Future<void> registerToken(String householdId) async {
    if (!_initialized || !messagingSupported || householdId.isEmpty) return;
    _householdId = householdId;
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    await _callable('registerToken').call({
      'householdId': householdId,
      'token': token,
    });
    if (_tokenListenerAttached) return;
    _tokenListenerAttached = true;
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      if (_householdId.isEmpty) return;
      _callable('registerToken').call({
        'householdId': _householdId,
        'token': newToken,
      });
    });
  }

  static Future<FamilyPairing> createHousehold() async {
    final result = await _callable('createHousehold').call();
    final data = _asMap(result.data);
    return FamilyPairing(
      householdId: data['householdId'] as String,
      pairCode: data['pairCode'] as String,
      role: 'parent',
    );
  }

  static Future<List<Child>> previewFamily(String pairCode) async {
    final result = await _callable('previewFamily').call({
      'pairCode': pairCode,
    });
    final data = _asMap(result.data);
    final children = data['children'];
    if (children is! List) return [];
    return children.map((item) => Child.fromJson(_asMap(item))).toList();
  }

  static Future<FamilyPairing> joinHousehold({
    required String pairCode,
    required String role,
    String? childId,
  }) async {
    final result = await _callable('joinHousehold').call({
      'pairCode': pairCode,
      'role': role,
      'childId': ?childId,
    });
    final data = _asMap(result.data);
    return FamilyPairing(
      householdId: data['householdId'] as String,
      pairCode: data['pairCode'] as String,
      role: data['role'] as String? ?? role,
      childId: data['childId'] as String?,
    );
  }

  static Future<void> upsertChildren(String householdId, List<Child> children) async {
    if (!_initialized || householdId.isEmpty) return;
    await _callable('upsertChildren').call({
      'householdId': householdId,
      'children': children.map((child) => child.toJson()).toList(),
    });
  }

  static Future<void> upsertChore(String householdId, Chore chore) async {
    if (!_initialized || householdId.isEmpty) return;
    await _callable('upsertChore').call({
      'householdId': householdId,
      'chore': chore.toJson(),
    });
  }

  static Future<FamilySnapshot?> getFamily(String householdId) async {
    if (!_initialized || householdId.isEmpty) return null;
    final result = await _callable('getFamily').call({
      'householdId': householdId,
    });
    final data = _asMap(result.data);
    return FamilySnapshot(
      children: _parseChildren(data['children']),
      chores: _parseChores(data['chores']),
    );
  }

  static Future<void> notifyChild({
    required String householdId,
    required String childId,
    required String title,
    required String body,
  }) async {
    if (!_initialized || householdId.isEmpty) return;
    await _callable('notifyChild').call({
      'householdId': householdId,
      'childId': childId,
      'title': title,
      'body': body,
    });
  }

  static Future<void> completeChoreRemote({
    required String householdId,
    required String choreId,
    required String childId,
    required String childName,
    required String choreTitle,
    required DateTime completedAt,
  }) async {
    if (!_initialized || householdId.isEmpty) return;
    await _callable('completeChoreRemote').call({
      'householdId': householdId,
      'choreId': choreId,
      'childId': childId,
      'childName': childName,
      'choreTitle': choreTitle,
      'completedAt': completedAt.toIso8601String(),
    });
  }

  static HttpsCallable _callable(String name) {
    return FirebaseFunctions.instanceFor(region: 'us-central1').httpsCallable(name);
  }

  static Map<String, dynamic> _asMap(Object? raw) {
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    return <String, dynamic>{};
  }

  static List<Child> _parseChildren(Object? raw) {
    if (raw is! List) return [];
    return raw.map((item) => Child.fromJson(_asMap(item))).toList();
  }

  static List<Chore> _parseChores(Object? raw) {
    if (raw is! List) return [];
    return raw.map((item) => Chore.fromJson(_asMap(item))).toList();
  }
}
