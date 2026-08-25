import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/app_settings.dart';
import '../models/child.dart';
import '../models/chore.dart';
import '../models/reward.dart';
import 'db_factory.dart';
import 'io_support.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'kids_chores.db';
  static const _version = 3;

  Database? _db;
  bool _factoryReady = false;

  Database get db {
    final database = _db;
    if (database == null) {
      throw StateError('Database not initialized. Call AppDatabase.instance.init() first.');
    }
    return database;
  }

  Future<void> init({String? path}) async {
    if (_db != null) return;
    _ensureFactory();
    final dbPath = path ?? await _defaultPath();
    _db = await openDatabase(
      dbPath,
      version: _version,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, version) async {
        await _createTables(database);
      },
      onUpgrade: (database, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _migrateToV2(database);
        }
        if (oldVersion < 3) {
          await _migrateToV3(database);
        }
      },
    );
  }

  void _ensureFactory() {
    if (_factoryReady) return;
    setupDatabaseFactory();
    _factoryReady = true;
  }

  Future<String> _defaultPath() async {
    if (isFlutterTest) {
      return inMemoryDatabasePath;
    }
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, _dbName);
  }

  Future<void> _createTables(Database database) async {
    await database.execute('''
      CREATE TABLE children (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        avatar_url TEXT NOT NULL,
        total_points INTEGER NOT NULL DEFAULT 0,
        current_streak INTEGER NOT NULL DEFAULT 0,
        last_completed_date TEXT,
        completed_chore_ids TEXT NOT NULL DEFAULT '[]',
        reward_redemptions TEXT NOT NULL DEFAULT '{}',
        color_argb INTEGER,
        photo_path TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE chores (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        assigned_to TEXT NOT NULL,
        points INTEGER NOT NULL,
        frequency TEXT NOT NULL,
        created_at TEXT NOT NULL,
        due_date TEXT,
        status TEXT NOT NULL,
        completed_at TEXT,
        completed_by TEXT,
        attachments TEXT
      )
    ''');
    await database.execute('''
      CREATE TABLE rewards (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        cost INTEGER NOT NULL,
        category TEXT NOT NULL,
        icon TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        max_redemptions_per_period INTEGER NOT NULL DEFAULT -1,
        period TEXT NOT NULL DEFAULT 'weekly',
        created_at TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE app_settings (
        id TEXT PRIMARY KEY,
        auto_assign_daily_chores INTEGER NOT NULL DEFAULT 1,
        require_approval_for_rewards INTEGER NOT NULL DEFAULT 1,
        enable_notifications INTEGER NOT NULL DEFAULT 1,
        parent_pin TEXT NOT NULL DEFAULT '',
        parent_name TEXT NOT NULL DEFAULT 'Parent',
        parent_avatar TEXT NOT NULL DEFAULT '🧑',
        parent_photo_path TEXT NOT NULL DEFAULT '',
        parent_color_argb INTEGER,
        household_id TEXT NOT NULL DEFAULT '',
        pair_code TEXT NOT NULL DEFAULT '',
        device_role TEXT NOT NULL DEFAULT '',
        device_child_id TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await database.execute(
      'CREATE INDEX idx_chores_assigned_to ON chores(assigned_to)',
    );
    await database.execute(
      'CREATE INDEX idx_chores_status ON chores(status)',
    );
  }

  Future<void> _migrateToV2(Database database) async {
    await database.execute('ALTER TABLE children ADD COLUMN color_argb INTEGER');
    await database.execute("ALTER TABLE children ADD COLUMN photo_path TEXT NOT NULL DEFAULT ''");
    await database.execute("ALTER TABLE app_settings ADD COLUMN parent_name TEXT NOT NULL DEFAULT 'Parent'");
    await database.execute("ALTER TABLE app_settings ADD COLUMN parent_avatar TEXT NOT NULL DEFAULT '🧑'");
    await database.execute("ALTER TABLE app_settings ADD COLUMN parent_photo_path TEXT NOT NULL DEFAULT ''");
    await database.execute('ALTER TABLE app_settings ADD COLUMN parent_color_argb INTEGER');
  }

  Future<void> _migrateToV3(Database database) async {
    await database.execute("ALTER TABLE app_settings ADD COLUMN household_id TEXT NOT NULL DEFAULT ''");
    await database.execute("ALTER TABLE app_settings ADD COLUMN pair_code TEXT NOT NULL DEFAULT ''");
    await database.execute("ALTER TABLE app_settings ADD COLUMN device_role TEXT NOT NULL DEFAULT ''");
    await database.execute("ALTER TABLE app_settings ADD COLUMN device_child_id TEXT NOT NULL DEFAULT ''");
  }

  Future<List<Child>> getChildren() async {
    final rows = await db.query('children', orderBy: 'created_at ASC');
    return rows.map(_childFromRow).toList();
  }

  Future<void> saveChildren(List<Child> children) async {
    await db.transaction((txn) async {
      await txn.delete('children');
      for (final child in children) {
        await txn.insert('children', _childToRow(child));
      }
    });
  }

  Future<List<Chore>> getChores() async {
    final rows = await db.query('chores', orderBy: 'created_at DESC');
    return rows.map(_choreFromRow).toList();
  }

  Future<void> deleteChore(String id) async {
    await db.delete('chores', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> saveChores(List<Chore> chores) async {
    await db.transaction((txn) async {
      await txn.delete('chores');
      for (final chore in chores) {
        await txn.insert('chores', _choreToRow(chore));
      }
    });
  }

  Future<List<Reward>> getRewards() async {
    final rows = await db.query('rewards', orderBy: 'created_at DESC');
    return rows.map(_rewardFromRow).toList();
  }

  Future<void> saveRewards(List<Reward> rewards) async {
    await db.transaction((txn) async {
      await txn.delete('rewards');
      for (final reward in rewards) {
        await txn.insert('rewards', _rewardToRow(reward));
      }
    });
  }

  Future<AppSettings> getAppSettings() async {
    final rows = await db.query('app_settings', limit: 1);
    if (rows.isEmpty) return AppSettings();
    return _settingsFromRow(rows.first);
  }

  Future<void> saveAppSettings(AppSettings settings) async {
    await db.transaction((txn) async {
      await txn.delete('app_settings');
      await txn.insert('app_settings', _settingsToRow(settings));
    });
  }

  Future<void> clearAll() async {
    await db.transaction((txn) async {
      await txn.delete('chores');
      await txn.delete('rewards');
      await txn.delete('children');
      await txn.delete('app_settings');
    });
  }

  Future<bool> isEmpty() async {
    final childRows = await db.rawQuery('SELECT COUNT(*) AS count FROM children');
    final choreRows = await db.rawQuery('SELECT COUNT(*) AS count FROM chores');
    final children = childRows.first['count'] as int? ?? 0;
    final chores = choreRows.first['count'] as int? ?? 0;
    return children == 0 && chores == 0;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Map<String, Object?> _childToRow(Child child) {
    return {
      'id': child.id,
      'name': child.name,
      'avatar_url': child.avatarUrl,
      'total_points': child.totalPoints,
      'current_streak': child.currentStreak,
      'last_completed_date': child.lastCompletedDate?.toIso8601String(),
      'completed_chore_ids': jsonEncode(child.completedChoreIds),
      'reward_redemptions': jsonEncode(child.rewardRedemptions),
      'color_argb': child.colorArgb,
      'photo_path': child.photoPath,
      'created_at': child.createdAt.toIso8601String(),
    };
  }

  Child _childFromRow(Map<String, Object?> row) {
    return Child(
      id: row['id'] as String,
      name: row['name'] as String,
      avatarUrl: row['avatar_url'] as String,
      totalPoints: row['total_points'] as int? ?? 0,
      currentStreak: row['current_streak'] as int? ?? 0,
      lastCompletedDate: _parseDate(row['last_completed_date'] as String?),
      completedChoreIds: _parseStringList(row['completed_chore_ids']),
      rewardRedemptions: _parseIntMap(row['reward_redemptions']),
      colorArgb: row['color_argb'] as int?,
      photoPath: row['photo_path'] as String? ?? '',
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  Map<String, Object?> _choreToRow(Chore chore) {
    return {
      'id': chore.id,
      'title': chore.title,
      'description': chore.description,
      'assigned_to': chore.assignedTo,
      'points': chore.points,
      'frequency': chore.frequency.name,
      'created_at': chore.createdAt.toIso8601String(),
      'due_date': chore.dueDate?.toIso8601String(),
      'status': chore.status.name,
      'completed_at': chore.completedAt?.toIso8601String(),
      'completed_by': chore.completedBy,
      'attachments': chore.attachments == null ? null : jsonEncode(chore.attachments),
    };
  }

  Chore _choreFromRow(Map<String, Object?> row) {
    final attachmentsRaw = row['attachments'] as String?;
    return Chore(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      assignedTo: row['assigned_to'] as String,
      points: row['points'] as int,
      frequency: ChoreFrequency.values.firstWhere(
        (e) => e.name == row['frequency'],
        orElse: () => ChoreFrequency.daily,
      ),
      createdAt: DateTime.parse(row['created_at'] as String),
      dueDate: _parseDate(row['due_date'] as String?),
      status: ChoreStatus.values.firstWhere(
        (e) => e.name == row['status'],
        orElse: () => ChoreStatus.pending,
      ),
      completedAt: _parseDate(row['completed_at'] as String?),
      completedBy: row['completed_by'] as String?,
      attachments: attachmentsRaw == null ? null : List<String>.from(jsonDecode(attachmentsRaw) as List),
    );
  }

  Map<String, Object?> _rewardToRow(Reward reward) {
    return {
      'id': reward.id,
      'title': reward.title,
      'description': reward.description,
      'cost': reward.cost,
      'category': reward.category.name,
      'icon': reward.icon,
      'is_active': reward.isActive ? 1 : 0,
      'max_redemptions_per_period': reward.maxRedemptionsPerPeriod,
      'period': reward.period,
      'created_at': reward.createdAt.toIso8601String(),
    };
  }

  Reward _rewardFromRow(Map<String, Object?> row) {
    return Reward(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String,
      cost: row['cost'] as int,
      category: RewardCategory.values.firstWhere(
        (e) => e.name == row['category'],
        orElse: () => RewardCategory.custom,
      ),
      icon: row['icon'] as String,
      isActive: (row['is_active'] as int? ?? 1) == 1,
      maxRedemptionsPerPeriod: row['max_redemptions_per_period'] as int? ?? -1,
      period: row['period'] as String? ?? 'weekly',
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  Map<String, Object?> _settingsToRow(AppSettings settings) {
    return {
      'id': settings.id,
      'auto_assign_daily_chores': settings.autoAssignDailyChores ? 1 : 0,
      'require_approval_for_rewards': settings.requireApprovalForRewards ? 1 : 0,
      'enable_notifications': settings.enableNotifications ? 1 : 0,
      'parent_pin': settings.parentPin,
      'parent_name': settings.parentName,
      'parent_avatar': settings.parentAvatar,
      'parent_photo_path': settings.parentPhotoPath,
      'parent_color_argb': settings.parentColorArgb,
      'household_id': settings.householdId,
      'pair_code': settings.pairCode,
      'device_role': settings.deviceRole,
      'device_child_id': settings.deviceChildId,
      'created_at': settings.createdAt.toIso8601String(),
      'updated_at': settings.updatedAt.toIso8601String(),
    };
  }

  AppSettings _settingsFromRow(Map<String, Object?> row) {
    return AppSettings(
      id: row['id'] as String,
      autoAssignDailyChores: (row['auto_assign_daily_chores'] as int? ?? 1) == 1,
      requireApprovalForRewards: (row['require_approval_for_rewards'] as int? ?? 1) == 1,
      enableNotifications: (row['enable_notifications'] as int? ?? 1) == 1,
      parentPin: row['parent_pin'] as String? ?? '',
      parentName: row['parent_name'] as String? ?? 'Parent',
      parentAvatar: row['parent_avatar'] as String? ?? '🧑',
      parentPhotoPath: row['parent_photo_path'] as String? ?? '',
      parentColorArgb: row['parent_color_argb'] as int?,
      householdId: row['household_id'] as String? ?? '',
      pairCode: row['pair_code'] as String? ?? '',
      deviceRole: row['device_role'] as String? ?? '',
      deviceChildId: row['device_child_id'] as String? ?? '',
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  List<String> _parseStringList(Object? value) {
    if (value == null) return [];
    final decoded = jsonDecode(value as String);
    return List<String>.from(decoded as List);
  }

  Map<String, int> _parseIntMap(Object? value) {
    if (value == null) return {};
    final decoded = jsonDecode(value as String) as Map<String, dynamic>;
    return decoded.map((key, item) => MapEntry(key, (item as num).toInt()));
  }
}
