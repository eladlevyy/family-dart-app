import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/child.dart';
import '../models/chore.dart';
import '../models/reward.dart';
import 'app_database.dart';

class StorageService {
  static const String _choresKey = 'chores';
  static const String _childrenKey = 'children';
  static const String _rewardsKey = 'rewards';
  static const String _settingsKey = 'settings';
  static const String _migratedKey = 'sqlite_migrated_v1';

  static final AppDatabase _db = AppDatabase.instance;

  static Future<void> init() async {
    await _db.init();
    await _migrateFromSharedPreferencesIfNeeded();
  }

  static Future<void> _migrateFromSharedPreferencesIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_migratedKey) == true) return;
    if (!await _db.isEmpty()) {
      await prefs.setBool(_migratedKey, true);
      return;
    }

    final childrenJson = prefs.getString(_childrenKey);
    if (childrenJson != null) {
      final list = jsonDecode(childrenJson) as List<dynamic>;
      await _db.saveChildren(list.map((item) => Child.fromJson(item as Map<String, dynamic>)).toList());
    }
    final choresJson = prefs.getString(_choresKey);
    if (choresJson != null) {
      final list = jsonDecode(choresJson) as List<dynamic>;
      await _db.saveChores(list.map((item) => Chore.fromJson(item as Map<String, dynamic>)).toList());
    }
    final rewardsJson = prefs.getString(_rewardsKey);
    if (rewardsJson != null) {
      final list = jsonDecode(rewardsJson) as List<dynamic>;
      await _db.saveRewards(list.map((item) => Reward.fromJson(item as Map<String, dynamic>)).toList());
    }
    final settingsJson = prefs.getString(_settingsKey);
    if (settingsJson != null) {
      await _db.saveAppSettings(
        AppSettings.fromJson(Map<String, dynamic>.from(jsonDecode(settingsJson) as Map)),
      );
    }

    await prefs.setBool(_migratedKey, true);
  }

  static Future<List<Chore>> getChores() => _db.getChores();

  static Future<void> saveChores(List<Chore> chores) => _db.saveChores(chores);

  static Future<void> deleteChore(String id) => _db.deleteChore(id);

  static Future<List<Child>> getChildren() => _db.getChildren();

  static Future<void> saveChildren(List<Child> children) => _db.saveChildren(children);

  static Future<List<Reward>> getRewards() => _db.getRewards();

  static Future<void> saveRewards(List<Reward> rewards) => _db.saveRewards(rewards);

  static Future<AppSettings> getAppSettings() => _db.getAppSettings();

  static Future<void> saveAppSettings(AppSettings settings) => _db.saveAppSettings(settings);

  static Future<void> clearAll() => _db.clearAll();

  static Future<Map<String, dynamic>> exportAllData() async {
    final chores = await getChores();
    final children = await getChildren();
    final rewards = await getRewards();
    final settings = await getAppSettings();
    return {
      'chores': chores.map((c) => c.toJson()).toList(),
      'children': children.map((c) => c.toJson()).toList(),
      'rewards': rewards.map((r) => r.toJson()).toList(),
      'settings': settings.toJson(),
    };
  }
}
