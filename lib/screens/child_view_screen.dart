import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system/tokens.dart';
import '../models/chore.dart';
import '../models/child.dart';
import '../providers/app_provider.dart';
import '../widgets/chore_card.dart';
import '../widgets/parent_gate.dart';
import '../widgets/child_avatar.dart';

class ChildViewScreen extends StatefulWidget {
  final String childId;

  const ChildViewScreen({super.key, required this.childId});

  @override
  State<ChildViewScreen> createState() => _ChildViewScreenState();
}

class _ChildViewScreenState extends State<ChildViewScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
        final child = provider.getChild(widget.childId);
        if (child == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Child Not Found')),
            body: const Center(child: Text('Child not found')),
          );
        }

        final pendingChores = provider.getPendingChoresForChild(widget.childId);
        final completedChores = provider.getCompletedChoresForChild(widget.childId);

        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(primary: child.color),
          ),
          child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            _exitToParent(provider);
          },
          child: Scaffold(
          backgroundColor: tokens.surface,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                ProfileAvatar(
                  emoji: child.avatarUrl,
                  photoPath: child.photoPath,
                  color: child.color,
                  radius: 18,
                ),
                const SizedBox(width: AppTokens.spaceMd),
                Expanded(child: Text("${child.name}'s Quest Board")),
              ],
            ),
            backgroundColor: child.color.withValues(alpha: 0.12),
            foregroundColor: tokens.textPrimary,
            elevation: 0,
            actions: [
              IconButton(
                tooltip: 'Parents',
                onPressed: () => _exitToParent(provider),
                icon: const Icon(Icons.lock_rounded),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: 'To Do (${pendingChores.length})'),
                Tab(text: 'Done (${completedChores.length})'),
              ],
            ),
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.space2xl),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      child.color.withValues(alpha: 0.35),
                      tokens.primary.withValues(alpha: 0.25),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(context, Icons.stars, '${child.totalPoints}', 'Points', tokens.warning),
                        _buildStatItem(context, Icons.local_fire_department, '${child.currentStreak}', 'Day Streak', tokens.primary),
                        _buildStatItem(context, Icons.check_circle, '${completedChores.length}', 'Completed', tokens.success),
                      ],
                    ),
                    if (child.currentStreak > 0) ...[
                      const SizedBox(height: AppTokens.spaceMd),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.spaceXl,
                          vertical: AppTokens.spaceSm,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                        ),
                        child: Text(
                          child.currentStreak >= 7
                              ? '🏆 Streak master! A full week!'
                              : child.currentStreak >= 3
                                  ? '⭐ Great job! ${7 - child.currentStreak} days to a week!'
                                  : '🌱 Just getting started! Keep going!',
                          style: AppTokens.labelLarge.copyWith(
                            color: tokens.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildChoreList(pendingChores, child, provider, true),
                    _buildChoreList(completedChores, child, provider, false),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
        );
      },
    );
  }

  Future<void> _exitToParent(AppProvider provider) async {
    final ok = await ParentGate.unlock(context, provider);
    if (!ok || !mounted) return;
    provider.setCurrentUser(null);
    Navigator.of(context).pop();
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String value, String label, Color bgColor) {
    final tokens = context.tokens;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppTokens.spaceMd),
          decoration: BoxDecoration(
            color: bgColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: bgColor, size: AppTokens.iconMd),
        ),
        const SizedBox(height: AppTokens.spaceXs),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: tokens.textPrimary,
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: AppTokens.labelSmall.copyWith(
            color: tokens.textPrimary.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildChoreList(
    List<Chore> chores,
    Child child,
    AppProvider provider,
    bool isPending,
  ) {
    final tokens = context.tokens;
    if (chores.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPending ? Icons.check_circle_outline : Icons.assignment_outlined,
              size: AppTokens.iconXl * 1.5,
              color: tokens.divider.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Text(
              isPending ? 'All caught up! 🎉' : 'No completed chores yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: tokens.textPrimary.withValues(alpha: 0.6),
                  ),
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              isPending ? 'Enjoy your free time!' : 'Complete chores to see them here',
              style: AppTokens.bodyMedium.copyWith(
                color: tokens.divider,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: AppTokens.spaceSm, bottom: AppTokens.space4xl),
      itemCount: chores.length,
      itemBuilder: (context, index) {
        final chore = chores[index];
        return ChoreCard(
          chore: chore,
          child: child,
          showChildName: false,
          isChildView: true,
          onComplete: isPending ? () => provider.completeChore(chore.id, widget.childId) : null,
          onUncomplete: !isPending ? () => provider.uncompleteChore(chore.id) : null,
        );
      },
    );
  }
}