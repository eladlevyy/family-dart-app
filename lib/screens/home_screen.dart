import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system/tokens.dart';
import '../models/chore.dart';
import '../models/child.dart';
import '../models/reward.dart';
import '../providers/app_provider.dart';
import '../widgets/chore_card.dart';
import '../widgets/child_avatar.dart';
import '../widgets/playful.dart';
import 'chore_management_screen.dart';
import 'child_management_screen.dart';
import 'rewards_screen.dart';
import 'child_view_screen.dart';
import '../widgets/parent_gate.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        if (!provider.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: tokens.surface,
          appBar: AppBar(
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: ProfileAvatar(
                emoji: provider.settings.parentAvatar,
                photoPath: provider.settings.parentPhotoPath,
                color: provider.settings.parentColor,
                radius: 18,
              ),
            ),
            title: Text(provider.settings.parentName),
            backgroundColor: Colors.transparent,
            foregroundColor: tokens.textPrimary,
            elevation: 0,
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'manage_chores':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ChoreManagementScreen()),
                      );
                      break;
                    case 'manage_children':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ChildManagementScreen()),
                      );
                      break;
                    case 'rewards':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RewardsScreen()),
                      );
                      break;
                    case 'switch_child':
                      _showSwitchChildDialog(context, provider);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'switch_child',
                    child: ListTile(
                      leading: Icon(Icons.child_care),
                      title: Text('Switch Child View'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'manage_chores',
                    child: ListTile(
                      leading: Icon(Icons.assignment),
                      title: Text('Manage Chores'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'manage_children',
                    child: ListTile(
                      leading: Icon(Icons.group),
                      title: Text('Manage Children'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'rewards',
                    child: ListTile(
                      leading: Icon(Icons.card_giftcard),
                      title: Text('Rewards'),
                    ),
                  ),
                ],
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Today'),
                Tab(text: 'All'),
                Tab(text: 'Rewards'),
              ],
            ),
          ),
          body: PlayfulBackground(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTodayTab(provider, tokens),
                _buildAllChoresTab(provider, tokens),
                _buildRewardsTab(provider, tokens),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddChoreDialog(context, provider),
            backgroundColor: tokens.primary,
            foregroundColor: tokens.textOnPrimary,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New chore'),
          ),
        );
      },
    );
  }

  Widget _buildTodayTab(AppProvider provider, AppTokensBase tokens) {
    final now = DateTime.now();
    final todayChores = provider.chores.where((c) {
      if (c.dueDate == null) return false;
      return c.dueDate!.year == now.year &&
          c.dueDate!.month == now.month &&
          c.dueDate!.day == now.day;
    }).toList();

    if (todayChores.isEmpty) {
      return _buildEmptyState(
        'No chores for today! 🎉',
        'Enjoy your free time or check "All Chores" tab',
      );
    }

    final choresByChild = <String, List<Chore>>{};
    for (final chore in todayChores) {
      choresByChild.putIfAbsent(chore.assignedTo, () => []).add(chore);
    }

    final childrenWidgets = <Widget>[
      ProgressBanner(
        done: todayChores.where((c) => c.status == ChoreStatus.completed).length,
        total: todayChores.length,
        title: 'Today\'s quest',
        subtitle: 'Check them off and grab those stars!',
      ),
    ];

    for (final entry in choresByChild.entries) {
      final child = provider.getChild(entry.key);
      final choreWidgets = entry.value.map((chore) => ChoreCard(
        chore: chore,
        child: provider.getChild(chore.assignedTo),
        showChildName: false,
        onComplete: () => provider.completeChore(chore.id, chore.assignedTo),
        onUncomplete: () => provider.uncompleteChore(chore.id),
        onDelete: () => _deleteChore(context, provider, chore),
      )).toList();

      childrenWidgets.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.spaceSm),
              child: Row(
                children: [
                  ChildAvatar(
                    child: child ?? Child(id: '', name: 'Unknown', avatarUrl: '?'),
                    radius: AppTokens.iconMd,
                  ),
                  const SizedBox(width: AppTokens.spaceMd),
                  Text(
                    child?.name ?? 'Unknown',
                    style: AppTokens.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: AppTokens.spaceMd),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.spaceMd,
                      vertical: AppTokens.spaceXs,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                    ),
                    child: Text(
                      '${entry.value.length} chores',
                      style: AppTokens.labelSmall.copyWith(
                        color: tokens.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ...choreWidgets,
            const SizedBox(height: AppTokens.spaceLg),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      children: childrenWidgets,
    );
  }

  Widget _buildAllChoresTab(AppProvider provider, AppTokensBase tokens) {
    if (provider.chores.isEmpty) {
      return _buildEmptyState(
        'No chores yet',
        'Tap the + button to add your first chore!',
      );
    }

    final pendingChores = provider.chores.where((c) => c.status == ChoreStatus.pending).toList();
    final completedChores = provider.chores.where((c) => c.status == ChoreStatus.completed).toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Pending (${pendingChores.length})'),
              Tab(text: 'Completed (${completedChores.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildChoreList(pendingChores, provider, true),
                _buildChoreList(completedChores, provider, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoreList(List<Chore> chores, AppProvider provider, bool isPending) {
    if (chores.isEmpty) {
      return _buildEmptyState(
        isPending ? 'All caught up! 🎉' : 'No completed chores',
        isPending ? 'Great job! No pending chores.' : 'Complete chores to see them here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      itemCount: chores.length,
      itemBuilder: (context, index) {
        final chore = chores[index];
        return ChoreCard(
          chore: chore,
          child: provider.getChild(chore.assignedTo),
          showChildName: true,
          onComplete: isPending ? () => provider.completeChore(chore.id, chore.assignedTo) : null,
          onUncomplete: !isPending ? () => provider.uncompleteChore(chore.id) : null,
          onDelete: () => _deleteChore(context, provider, chore),
        );
      },
    );
  }

  Widget _buildRewardsTab(AppProvider provider, AppTokensBase tokens) {
    final activeRewards = provider.getActiveRewards();

    if (activeRewards.isEmpty) {
      return _buildEmptyState(
        'No rewards available',
        'Add rewards in the menu to motivate kids!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      itemCount: activeRewards.length,
      itemBuilder: (context, index) {
        final reward = activeRewards[index];
        return Card(
          margin: AppTokens.cardMargin,
          elevation: AppTokens.elevation1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
          child: ListTile(
            contentPadding: AppTokens.cardPadding,
            leading: CircleAvatar(
              radius: AppTokens.iconMd,
              backgroundColor: tokens.warning.withValues(alpha: 0.1),
              child: Icon(Icons.card_giftcard, color: tokens.warning, size: AppTokens.iconMd),
            ),
            title: Text(reward.title, style: AppTokens.titleMedium),
            subtitle: Text(reward.description, style: AppTokens.bodyMedium.copyWith(
              color: tokens.textPrimary.withValues(alpha: 0.6),
            )),
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${reward.cost}',
                  style: AppTokens.titleMedium.copyWith(
                    color: tokens.warning,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('points', style: AppTokens.labelSmall.copyWith(
                  color: tokens.textPrimary.withValues(alpha: 0.6),
                )),
              ],
            ),
            onTap: () => _showRedeemDialog(context, provider, reward),
          ),
        );
      },
    );
  }

  Future<void> _deleteChore(BuildContext context, AppProvider provider, Chore chore) async {
    final ok = await confirmDeleteChore(context, chore);
    if (!ok || !mounted) return;
    await provider.deleteChore(chore.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${chore.title}'),
        backgroundColor: context.tokens.success,
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return EmptyHero(
      icon: Icons.auto_awesome_rounded,
      title: title,
      subtitle: subtitle,
    );
  }

  void _showSwitchChildDialog(BuildContext context, AppProvider provider) {
    if (provider.children.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Add a child first'),
          backgroundColor: context.tokens.error,
        ),
      );
      return;
    }
    final tokens = context.tokens;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Child View', style: AppTokens.titleLarge),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: provider.children.length,
            itemBuilder: (context, index) {
              final child = provider.children[index];
              return ListTile(
                leading: ChildAvatar(
                  child: child,
                  radius: AppTokens.iconMd,
                ),
                title: Text(child.name, style: AppTokens.titleMedium),
                subtitle: Text('${provider.getPendingChoresForChild(child.id).length} pending chores',
                    style: AppTokens.bodySmall.copyWith(
                      color: tokens.textPrimary.withValues(alpha: 0.6),
                    )),
                onTap: () => _enterChildView(context, provider, child),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTokens.labelLarge),
          ),
        ],
      ),
    );
  }

  Future<void> _enterChildView(BuildContext dialogContext, AppProvider provider, Child child) async {
    Navigator.pop(dialogContext);
    if (!mounted) return;
    final ready = await ParentGate.ensurePin(context, provider);
    if (!ready || !mounted) return;
    provider.setCurrentUser(child.id);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChildViewScreen(childId: child.id)),
    );
  }

  void _showRedeemDialog(BuildContext context, AppProvider provider, Reward reward) {
    if (provider.currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Select a child first'),
          backgroundColor: context.tokens.error,
        ),
      );
      return;
    }

    final tokens = context.tokens;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Redeem ${reward.title}?', style: AppTokens.titleLarge),
        content: Text('This will cost ${reward.cost} points.', style: AppTokens.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTokens.labelLarge),
          ),
          FilledButton(
            onPressed: () {
              provider.redeemReward(reward.id, provider.currentUserId!);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Redeemed ${reward.title}!'),
                  backgroundColor: tokens.success,
                ),
              );
            },
            child: Text('Redeem', style: AppTokens.labelLarge),
          ),
        ],
      ),
    );
  }

  void _showAddChoreDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AddChoreDialog(provider: provider),
    );
  }
}

class AddChoreDialog extends StatefulWidget {
  final AppProvider provider;

  const AddChoreDialog({super.key, required this.provider});

  @override
  State<AddChoreDialog> createState() => _AddChoreDialogState();
}

class _AddChoreDialogState extends State<AddChoreDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pointsController = TextEditingController(text: '5');
  Child? _selectedChild;
  ChoreFrequency _frequency = ChoreFrequency.daily;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dueDate = DateTime(now.year, now.month, now.day, 18);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.provider.children;
    final tokens = context.tokens;

    return AlertDialog(
      title: Text('Add Chore', style: AppTokens.titleLarge),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g., Make bed',
                  ),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppTokens.spaceMd),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description (optional)',
                    hintText: 'e.g., Pull up covers, fluff pillows',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: AppTokens.spaceMd),
                DropdownButtonFormField<Child>(
                  initialValue: _selectedChild,
                  decoration: InputDecoration(
                    labelText: 'Assign to',
                  ),
                  items: children
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedChild = v),
                  validator: (v) => v == null ? 'Select a child' : null,
                ),
                const SizedBox(height: AppTokens.spaceMd),
                DropdownButtonFormField<ChoreFrequency>(
                  initialValue: _frequency,
                  decoration: InputDecoration(
                    labelText: 'Repeats',
                    helperText: _frequency.hint,
                  ),
                  items: ChoreFrequency.values
                      .map((f) => DropdownMenuItem(
                            value: f,
                            child: Text(f.label),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _frequency = v!),
                ),
                const SizedBox(height: AppTokens.spaceMd),
                TextFormField(
                  controller: _pointsController,
                  decoration: InputDecoration(
                    labelText: 'Points',
                    prefixIcon: Icon(Icons.stars, color: tokens.warning),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v!.isEmpty) return 'Required';
                    if (int.tryParse(v) == null) return 'Must be a number';
                    return null;
                  },
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null && mounted) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (time != null && mounted) {
                              setState(() {
                                _dueDate = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                  time.hour,
                                  time.minute,
                                );
                              });
                            }
                          }
                        },
                        icon: Icon(Icons.calendar_today, size: AppTokens.iconXs),
                        label: Text(_dueDate == null
                            ? 'Set Due Date (optional)'
                            : 'Due: ${_dueDate!.toLocal().toString().split('.')[0]}'),
                      ),
                    ),
                    if (_dueDate != null) ...[
                      const SizedBox(width: AppTokens.spaceSm),
                      IconButton(
                        onPressed: () => setState(() => _dueDate = null),
                        icon: Icon(Icons.clear, size: AppTokens.iconXs),
                        tooltip: 'Clear due date',
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: AppTokens.labelLarge),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate() && _selectedChild != null) {
              final chore = Chore(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                assignedTo: _selectedChild!.id,
                points: int.parse(_pointsController.text),
                frequency: _frequency,
                dueDate: _dueDate ??
                    (_frequency == ChoreFrequency.oneTime
                        ? null
                        : DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 18)),
              );
              widget.provider.addChore(chore);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Chore added!'),
                  backgroundColor: tokens.success,
                ),
              );
            }
          },
          child: Text('Add', style: AppTokens.labelLarge),
        ),
      ],
    );
  }
}