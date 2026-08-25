import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system/tokens.dart';
import '../models/child.dart';
import '../providers/app_provider.dart';
import '../widgets/child_avatar.dart';
import '../widgets/child_editor_dialog.dart';

class ChildManagementScreen extends StatefulWidget {
  const ChildManagementScreen({super.key});

  @override
  State<ChildManagementScreen> createState() => _ChildManagementScreenState();
}

class _ChildManagementScreenState extends State<ChildManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: tokens.surface,
          appBar: AppBar(
            title: Text('Manage Children', style: AppTokens.titleLarge),
            backgroundColor: tokens.surface,
            foregroundColor: tokens.textPrimary,
            elevation: 0,
          ),
          body: provider.children.isEmpty
              ? _buildEmptyState(context, provider)
              : ListView.builder(
                  padding: AppTokens.screenPadding,
                  itemCount: provider.children.length,
                  itemBuilder: (context, index) {
                    final child = provider.children[index];
                    return _buildChildCard(context, child, provider);
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddChildDialog(context, provider),
            backgroundColor: tokens.primary,
            foregroundColor: tokens.textOnPrimary,
            child: Icon(Icons.add, size: AppTokens.iconMd),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, AppProvider provider) {
    final tokens = context.tokens;
    return Center(
      child: Padding(
        padding: AppTokens.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.child_care_outlined,
              size: AppTokens.iconXl * 2,
              color: tokens.divider.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Text(
              'No children added yet',
              style: AppTokens.headlineSmall.copyWith(
                color: tokens.textPrimary.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              'Add your first child to get started',
              style: AppTokens.bodyMedium.copyWith(
                color: tokens.divider,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.spaceXl),
            FilledButton.icon(
              onPressed: () => _showAddChildDialog(context, provider),
              icon: Icon(Icons.add, size: AppTokens.iconSm),
              label: Text('Add Child', style: AppTokens.labelLarge),
              style: FilledButton.styleFrom(
                padding: AppTokens.buttonPadding,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildCard(BuildContext context, Child child, AppProvider provider) {
    final tokens = context.tokens;
    final pendingCount = provider.getPendingChoresForChild(child.id).length;

    return Card(
      margin: AppTokens.cardMargin,
      elevation: AppTokens.elevation1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
      child: Padding(
        padding: AppTokens.cardPadding,
        child: Row(
          children: [
            ChildAvatar(
              child: child,
              radius: AppTokens.iconLg,
            ),
            const SizedBox(width: AppTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    style: AppTokens.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceXs),
                  Text(
                    '$pendingCount pending chores',
                    style: AppTokens.bodySmall.copyWith(
                      color: tokens.textPrimary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    _showEditChildDialog(context, provider, child);
                    break;
                  case 'delete':
                    _confirmDeleteChild(context, provider, child);
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: AppTokens.iconSm, color: tokens.textPrimary),
                      const SizedBox(width: AppTokens.spaceSm),
                      Text('Edit', style: AppTokens.labelLarge),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: AppTokens.iconSm, color: tokens.error),
                      const SizedBox(width: AppTokens.spaceSm),
                      Text('Delete', style: AppTokens.labelLarge.copyWith(color: tokens.error)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddChildDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (_) => ChildEditorDialog(provider: provider),
    );
  }

  void _showEditChildDialog(BuildContext context, AppProvider provider, Child child) {
    showDialog(
      context: context,
      builder: (_) => ChildEditorDialog(provider: provider, child: child),
    );
  }

  void _confirmDeleteChild(BuildContext context, AppProvider provider, Child child) {
    final tokens = context.tokens;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Child', style: AppTokens.titleLarge),
        content: Text(
          'Are you sure you want to delete ${child.name}? This will also remove all their chores and rewards.',
          style: AppTokens.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTokens.labelLarge),
          ),
          FilledButton(
            onPressed: () {
              provider.deleteChild(child.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${child.name} deleted'),
                  backgroundColor: tokens.warning,
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: tokens.error,
            ),
            child: Text('Delete', style: AppTokens.labelLarge),
          ),
        ],
      ),
    );
  }
}