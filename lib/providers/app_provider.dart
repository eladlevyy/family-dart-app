import 'package:flutter/foundation.dart';
import '../models/chore.dart';
import '../models/child.dart';
import '../models/reward.dart';
import '../models/app_settings.dart';
import '../services/family_cloud.dart';
import '../services/storage_service.dart';

enum AppView { parent, child }

class AppProvider extends ChangeNotifier {
  List<Chore> _chores = [];
  List<Child> _children = [];
  List<Reward> _rewards = [];
  AppSettings _settings = AppSettings();
  bool _isInitialized = false;
  String? _currentUserId; // for parent/child mode switching
  AppView _currentView = AppView.parent;

  List<Chore> get chores => List.unmodifiable(_chores);
  List<Child> get children => List.unmodifiable(_children);
  List<Reward> get rewards => List.unmodifiable(_rewards);
  AppSettings get settings => _settings;
  bool get isInitialized => _isInitialized;
  String? get currentUserId => _currentUserId;
  AppView get currentView => _currentView;

  // Get chores for a specific child
  List<Chore> getChoresForChild(String childId) {
    return _chores.where((c) => c.assignedTo == childId).toList();
  }

  // Get pending chores for a child
  List<Chore> getPendingChoresForChild(String childId) {
    return _chores
        .where((c) => c.assignedTo == childId && c.status == ChoreStatus.pending)
        .toList();
  }

  // Get completed chores for a child
  List<Chore> getCompletedChoresForChild(String childId) {
    return _chores
        .where((c) => c.assignedTo == childId && c.status == ChoreStatus.completed)
        .toList();
  }

  // Get child by ID
  Child? getChild(String id) {
    try {
      return _children.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // Get active rewards
  List<Reward> getActiveRewards() {
    return _rewards.where((r) => r.isActive).toList();
  }

  // Initialize app data
  Future<void> initialize() async {
    if (_isInitialized) return;

    await StorageService.init();

    _chores = await StorageService.getChores();
    _children = await StorageService.getChildren();
    _rewards = await StorageService.getRewards();
    _settings = await StorageService.getAppSettings();

    // Add sample data if empty
    if (_children.isEmpty && !_settings.isChildDevice) {
      await _addSampleData();
    }

    await refreshRecurringChores(notify: false);
    await pullFamilyUpdates();
    if (_settings.isChildDevice && _settings.deviceChildId.isNotEmpty) {
      _currentUserId = _settings.deviceChildId;
      _currentView = AppView.child;
    }
    await FamilyCloud.registerToken(_settings.householdId);

    _isInitialized = true;
    notifyListeners();
  }

  /// Resets daily / weekly / monthly chores once their due period has passed.
  Future<void> refreshRecurringChores({bool notify = true}) async {
    if (!_settings.autoAssignDailyChores) return;

    final now = DateTime.now();
    var changed = false;
    for (var i = 0; i < _chores.length; i++) {
      final rolled = _chores[i].rolledIntoCurrentPeriod(now);
      if (rolled.status != _chores[i].status ||
          rolled.dueDate != _chores[i].dueDate ||
          rolled.completedAt != _chores[i].completedAt) {
        _chores[i] = rolled;
        changed = true;
      }
    }

    if (!changed) return;
    await _saveChores();
    if (notify) notifyListeners();
  }

  Future<int> deleteCompletedOneTimeChores() async {
    final before = _chores.length;
    _chores.removeWhere(
      (c) => c.status == ChoreStatus.completed && c.frequency == ChoreFrequency.oneTime,
    );
    final removed = before - _chores.length;
    if (removed == 0) return 0;
    await _saveChores();
    notifyListeners();
    return removed;
  }

  Future<void> _addSampleData() async {
    // Sample children
    final child1 = Child(
      name: 'Emma',
      avatarUrl: '👧',
      totalPoints: 45,
      currentStreak: 3,
    );
    final child2 = Child(
      name: 'Liam',
      avatarUrl: '👦',
      totalPoints: 32,
      currentStreak: 1,
    );

    _children = [child1, child2];

    // Sample chores
    final now = DateTime.now();
    final chores = [
      Chore(
        title: 'Make Bed',
        description: 'Straighten sheets and arrange pillows',
        assignedTo: child1.id,
        points: 5,
        frequency: ChoreFrequency.daily,
        dueDate: DateTime(now.year, now.month, now.day, 9, 0),
      ),
      Chore(
        title: 'Feed Pet',
        description: 'Give food and fresh water to the dog',
        assignedTo: child2.id,
        points: 10,
        frequency: ChoreFrequency.daily,
        dueDate: DateTime(now.year, now.month, now.day, 7, 30),
      ),
      Chore(
        title: 'Clean Room',
        description: 'Put away toys, make bed, vacuum floor',
        assignedTo: child1.id,
        points: 20,
        frequency: ChoreFrequency.weekly,
        dueDate: DateTime(now.year, now.month, now.day + 2, 17, 0),
      ),
      Chore(
        title: 'Take Out Trash',
        description: 'Collect trash from all rooms and take to curb',
        assignedTo: child2.id,
        points: 15,
        frequency: ChoreFrequency.weekly,
        dueDate: DateTime(now.year, now.month, now.day + 1, 18, 0),
      ),
      Chore(
        title: 'Do Dishes',
        description: 'Load/unload dishwasher or hand wash',
        assignedTo: child1.id,
        points: 10,
        frequency: ChoreFrequency.daily,
        dueDate: DateTime(now.year, now.month, now.day, 19, 0),
      ),
    ];

    _chores = chores;

    // Sample rewards
    _rewards = [
      Reward(
        title: '30 min Screen Time',
        description: 'Extra 30 minutes of tablet/TV time',
        cost: 20,
        category: RewardCategory.screenTime,
        icon: '📱',
      ),
      Reward(
        title: 'Ice Cream Treat',
        description: 'Trip to get ice cream',
        cost: 30,
        category: RewardCategory.treats,
        icon: '🍦',
      ),
      Reward(
        title: 'New Small Toy',
        description: 'Pick a toy under \$10',
        cost: 50,
        category: RewardCategory.toys,
        icon: '🧸',
      ),
      Reward(
        title: 'Movie Night Choice',
        description: 'Pick the family movie',
        cost: 25,
        category: RewardCategory.activities,
        icon: '🎬',
      ),
      Reward(
        title: 'Stay Up 30 Min Later',
        description: 'Extended bedtime on weekend',
        cost: 15,
        category: RewardCategory.custom,
        icon: '⏰',
      ),
    ];

    await _saveAll();
  }

  // Chore operations
  Future<void> addChore(Chore chore) async {
    _chores.add(chore);
    await _saveChores();
    notifyListeners();
    await _publishNewChore(chore);
  }

  Future<void> updateChore(Chore chore) async {
    final index = _chores.indexWhere((c) => c.id == chore.id);
    if (index != -1) {
      _chores[index] = chore;
      await _saveChores();
      notifyListeners();
    }
  }

  Future<void> deleteChore(String id) async {
    _chores.removeWhere((c) => c.id == id);
    notifyListeners();
    await StorageService.deleteChore(id);
  }

  Future<void> completeChore(String choreId, String childId) async {
    final choreIndex = _chores.indexWhere((c) => c.id == choreId);
    if (choreIndex == -1) return;

    final chore = _chores[choreIndex];
    if (chore.status == ChoreStatus.completed) return;

    final updatedChore = chore.copyWith(
      status: ChoreStatus.completed,
      completedAt: DateTime.now(),
      completedBy: childId,
    );

    _chores[choreIndex] = updatedChore;

    // Update child points and streak
    final childIndex = _children.indexWhere((c) => c.id == childId);
    if (childIndex != -1) {
      final child = _children[childIndex];
      final newPoints = child.totalPoints + chore.points;

      int newStreak = child.currentStreak;
      final now = DateTime.now();
      if (child.lastCompletedDate != null) {
        final diff = now.difference(child.lastCompletedDate!).inDays;
        if (diff == 1) {
          newStreak = child.currentStreak + 1;
        } else if (diff > 1) {
          newStreak = 1;
        }
      } else {
        newStreak = 1;
      }

      final updatedChild = child.copyWith(
        totalPoints: newPoints,
        currentStreak: newStreak,
        lastCompletedDate: now,
        completedChoreIds: [...child.completedChoreIds, choreId],
      );
      _children[childIndex] = updatedChild;
    }

    await _saveAll();
    notifyListeners();
    await _publishCompletedChore(updatedChore, childId);
  }

  Future<void> uncompleteChore(String choreId) async {
    final choreIndex = _chores.indexWhere((c) => c.id == choreId);
    if (choreIndex == -1) return;

    final chore = _chores[choreIndex];
    if (chore.status != ChoreStatus.completed) return;

    final childId = chore.completedBy;
    if (childId == null) return;

    final updatedChore = chore.copyWith(
      status: ChoreStatus.pending,
      completedAt: null,
      completedBy: null,
    );
    _chores[choreIndex] = updatedChore;

    // Deduct points from child
    final childIndex = _children.indexWhere((c) => c.id == childId);
    if (childIndex != -1) {
      final child = _children[childIndex];
      final newPoints = (child.totalPoints - chore.points).clamp(0, double.infinity).toInt();
      final updatedChild = child.copyWith(
        totalPoints: newPoints,
        completedChoreIds: child.completedChoreIds.where((id) => id != choreId).toList(),
      );
      _children[childIndex] = updatedChild;
    }

    await _saveAll();
    notifyListeners();
  }

  // Child operations
  Future<void> addChild(Child child) async {
    _children.add(child);
    await _saveChildren();
    notifyListeners();
    await _publishChildren();
  }

  Future<void> updateChild(Child child) async {
    final index = _children.indexWhere((c) => c.id == child.id);
    if (index != -1) {
      _children[index] = child;
      await _saveChildren();
      notifyListeners();
      await _publishChildren();
    }
  }

  Future<void> deleteChild(String id) async {
    // Also delete associated chores
    _chores.removeWhere((c) => c.assignedTo == id);
    _children.removeWhere((c) => c.id == id);
    await _saveAll();
    notifyListeners();
    await _publishChildren();
  }
  Future<void> addReward(Reward reward) async {
    _rewards.add(reward);
    await _saveRewards();
    notifyListeners();
  }

  Future<void> updateReward(Reward reward) async {
    final index = _rewards.indexWhere((r) => r.id == reward.id);
    if (index != -1) {
      _rewards[index] = reward;
      await _saveRewards();
      notifyListeners();
    }
  }

  Future<void> deleteReward(String id) async {
    _rewards.removeWhere((r) => r.id == id);
    await _saveRewards();
    notifyListeners();
  }

  Future<void> redeemReward(String rewardId, String childId) async {
    final rewardIndex = _rewards.indexWhere((r) => r.id == rewardId);
    if (rewardIndex == -1) return;

    final reward = _rewards[rewardIndex];
    final childIndex = _children.indexWhere((c) => c.id == childId);
    if (childIndex == -1) return;

    final child = _children[childIndex];
    if (child.totalPoints < reward.cost) return;

    final newPoints = child.totalPoints - reward.cost;
    final updatedRedemptions = Map<String, int>.from(child.rewardRedemptions);
    updatedRedemptions[rewardId] = (updatedRedemptions[rewardId] ?? 0) + 1;

    final updatedChild = child.copyWith(
      totalPoints: newPoints,
      rewardRedemptions: updatedRedemptions,
    );
    _children[childIndex] = updatedChild;

    await _saveAll();
    notifyListeners();
  }

  // Switch user mode (parent/child)
  void setCurrentUser(String? userId) {
    _currentUserId = userId;
    _currentView = userId != null ? AppView.child : AppView.parent;
    notifyListeners();
  }

  Future<void> createParentDevice() async {
    final pairing = await FamilyCloud.createHousehold();
    await updateSettings(
      _settings.copyWith(
        householdId: pairing.householdId,
        pairCode: pairing.pairCode,
        deviceRole: 'parent',
        deviceChildId: '',
      ),
    );
    await _publishChildren();
    for (final chore in _chores) {
      await FamilyCloud.upsertChore(_settings.householdId, chore);
    }
    await FamilyCloud.registerToken(_settings.householdId);
  }

  Future<void> joinChildDevice({
    required String pairCode,
    required String childId,
  }) async {
    final pairing = await FamilyCloud.joinHousehold(
      pairCode: pairCode,
      role: 'child',
      childId: childId,
    );
    await updateSettings(
      _settings.copyWith(
        householdId: pairing.householdId,
        pairCode: pairing.pairCode,
        deviceRole: 'child',
        deviceChildId: childId,
      ),
    );
    await pullFamilyUpdates();
    setCurrentUser(childId);
    await FamilyCloud.registerToken(_settings.householdId);
  }

  Future<void> pullFamilyUpdates() async {
    if (!_settings.isPaired) return;
    try {
      final snapshot = await FamilyCloud.getFamily(_settings.householdId);
      if (snapshot == null) return;
      if (_settings.isChildDevice) {
        if (snapshot.children.isNotEmpty) {
          _children = snapshot.children;
        }
        if (snapshot.chores.isNotEmpty) {
          _chores = snapshot.chores;
        }
        await _saveAll();
      } else {
        var changed = false;
        for (final remote in snapshot.chores) {
          final index = _chores.indexWhere((chore) => chore.id == remote.id);
          if (index == -1) {
            _chores.add(remote);
            changed = true;
          } else if (remote.status == ChoreStatus.completed &&
              _chores[index].status != ChoreStatus.completed) {
            _chores[index] = remote;
            changed = true;
          }
        }
        if (changed) {
          await _saveChores();
        }
      }
      notifyListeners();
    } catch (error) {
      debugPrint('Family sync failed: $error');
    }
  }

  Future<void> _publishChildren() async {
    if (!_settings.isParentDevice) return;
    try {
      await FamilyCloud.upsertChildren(_settings.householdId, _children);
    } catch (error) {
      debugPrint('Child sync failed: $error');
    }
  }

  Future<void> _publishNewChore(Chore chore) async {
    if (!_settings.isParentDevice) return;
    try {
      await FamilyCloud.upsertChore(_settings.householdId, chore);
      if (!_settings.enableNotifications) return;
      final child = getChild(chore.assignedTo);
      await FamilyCloud.notifyChild(
        householdId: _settings.householdId,
        childId: chore.assignedTo,
        title: 'New chore',
        body: child == null
            ? chore.title
            : '${child.name}: ${chore.title}',
      );
    } catch (error) {
      debugPrint('Chore push failed: $error');
    }
  }

  Future<void> _publishCompletedChore(Chore chore, String childId) async {
    if (!_settings.isPaired || !_settings.enableNotifications) return;
    if (!_settings.isChildDevice && _currentView != AppView.child) return;
    try {
      final child = getChild(childId);
      await FamilyCloud.completeChoreRemote(
        householdId: _settings.householdId,
        choreId: chore.id,
        childId: childId,
        childName: child?.name ?? 'A child',
        choreTitle: chore.title,
        completedAt: chore.completedAt ?? DateTime.now(),
      );
    } catch (error) {
      debugPrint('Done push failed: $error');
    }
  }

  // Settings operations
  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    await StorageService.saveAppSettings(_settings);
    notifyListeners();
  }

  // Reset all data
  Future<void> resetAllData() async {
    _chores.clear();
    _children.clear();
    _rewards.clear();
    _settings = AppSettings();
    await StorageService.clearAll();
    await StorageService.saveAppSettings(_settings);
    await _addSampleData();
    notifyListeners();
  }

  // Private save methods
  Future<void> _saveAll() async {
    await Future.wait([
      _saveChores(),
      _saveChildren(),
      _saveRewards(),
    ]);
  }

  Future<void> _saveChores() async {
    await StorageService.saveChores(List<Chore>.from(_chores));
  }

  Future<void> _saveChildren() async {
    await StorageService.saveChildren(_children);
  }

  Future<void> _saveRewards() async {
    await StorageService.saveRewards(_rewards);
  }
}