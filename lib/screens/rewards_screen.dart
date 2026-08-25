import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system/tokens.dart';
import '../models/reward.dart';
import '../providers/app_provider.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  bool _showInactive = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final rewards = _showInactive
            ? provider.rewards
            : provider.getActiveRewards();

        return Scaffold(
          backgroundColor: tokens.surface,
          appBar: AppBar(
            title: Text('Rewards', style: AppTokens.titleLarge),
            backgroundColor: tokens.surface,
            foregroundColor: tokens.textPrimary,
            elevation: 0,
            actions: [
              IconButton(
                icon: Icon(
                  _showInactive ? Icons.visibility : Icons.visibility_off,
                  size: AppTokens.iconMd,
                  color: tokens.textPrimary,
                ),
                onPressed: () => setState(() => _showInactive = !_showInactive),
                tooltip: _showInactive ? 'Hide Inactive' : 'Show Inactive',
              ),
            ],
          ),
          body: rewards.isEmpty
              ? _buildEmptyState(context, provider)
              : ListView.builder(
                  padding: AppTokens.screenPadding,
                  itemCount: rewards.length,
                  itemBuilder: (context, index) {
                    final reward = rewards[index];
                    return _buildRewardCard(context, reward, provider);
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddRewardDialog(context, provider),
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
    final hasRewards = provider.rewards.isNotEmpty;

    return Center(
      child: Padding(
        padding: AppTokens.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.card_giftcard_outlined,
              size: AppTokens.iconXl * 2,
              color: tokens.divider.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Text(
              hasRewards ? 'No active rewards' : 'No rewards yet',
              style: AppTokens.headlineSmall.copyWith(
                color: tokens.textPrimary.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              hasRewards
                  ? 'Try showing inactive rewards'
                  : 'Tap + to add your first reward!',
              style: AppTokens.bodyMedium.copyWith(
                color: tokens.divider,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardCard(BuildContext context, Reward reward, AppProvider provider) {
    final tokens = context.tokens;
    final categoryColor = _getCategoryColor(reward.category);
    final categoryLabel = _getCategoryLabel(reward.category);

    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceMd),
      color: tokens.card,
      elevation: AppTokens.elevation2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        side: BorderSide(color: tokens.divider.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: () => _showEditRewardDialog(context, provider, reward),
        child: Padding(
          padding: AppTokens.cardPadding,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Text(
                  reward.icon,
                  style: TextStyle(fontSize: AppTokens.iconXl),
                ),
              ),
              const SizedBox(width: AppTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reward.title,
                            style: AppTokens.titleMedium.copyWith(
                              color: reward.isActive ? tokens.textPrimary : tokens.divider,
                            ),
                          ),
                        ),
                        if (!reward.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.spaceSm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.warning.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                            ),
                            child: Text(
                              'Inactive',
                              style: AppTokens.labelSmall.copyWith(color: tokens.warning),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.spaceXs),
                    if (reward.description.isNotEmpty)
                      Text(
                        reward.description,
                        style: AppTokens.bodySmall.copyWith(color: tokens.textPrimary.withValues(alpha: 0.6)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: AppTokens.spaceSm),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.spaceSm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                          ),
                          child: Text(
                            categoryLabel,
                            style: AppTokens.labelSmall.copyWith(color: categoryColor),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(
                              Icons.stars,
                              size: AppTokens.iconSm,
                              color: tokens.warning,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${reward.cost}',
                              style: AppTokens.bodyLarge.copyWith(
                                color: tokens.warning,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      _showEditRewardDialog(context, provider, reward);
                      break;
                    case 'toggle':
                      provider.updateReward(reward.copyWith(isActive: !reward.isActive));
                      break;
                    case 'delete':
                      _confirmDeleteReward(context, provider, reward);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit, size: AppTokens.iconSm, color: tokens.textPrimary),
                      title: Text('Edit', style: AppTokens.bodyMedium),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: ListTile(
                      leading: Icon(
                        reward.isActive ? Icons.visibility_off : Icons.visibility,
                        size: AppTokens.iconSm,
                        color: tokens.textPrimary,
                      ),
                      title: Text(
                        reward.isActive ? 'Deactivate' : 'Activate',
                        style: AppTokens.bodyMedium,
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, size: AppTokens.iconSm, color: tokens.error),
                      title: Text('Delete', style: AppTokens.bodyMedium.copyWith(color: tokens.error)),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
                icon: Icon(Icons.more_vert, size: AppTokens.iconMd, color: tokens.divider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddRewardDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => _AddEditRewardDialog(provider: provider),
    );
  }

  void _showEditRewardDialog(BuildContext context, AppProvider provider, Reward reward) {
    showDialog(
      context: context,
      builder: (context) => _AddEditRewardDialog(provider: provider, reward: reward),
    );
  }

  void _confirmDeleteReward(BuildContext context, AppProvider provider, Reward reward) {
    final tokens = context.tokens;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Reward?', style: AppTokens.titleLarge),
        content: Text('Delete "${reward.title}"? This cannot be undone.', style: AppTokens.bodyMedium),
        actionsPadding: AppTokens.cardMargin.copyWith(top: 0),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTokens.labelLarge),
          ),
          FilledButton(
            onPressed: () {
              provider.deleteReward(reward.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Reward deleted'),
                  backgroundColor: tokens.success,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: tokens.error),
            child: Text('Delete', style: AppTokens.labelLarge.copyWith(color: tokens.textOnPrimary)),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(RewardCategory category) {
    final tokens = context.tokens;
    switch (category) {
      case RewardCategory.screenTime:
        return const Color(0xFF5B8DEF);
      case RewardCategory.treats:
        return const Color(0xFFFF8A65);
      case RewardCategory.toys:
        return const Color(0xFFAB47BC);
      case RewardCategory.activities:
        return const Color(0xFF26A69A);
      case RewardCategory.custom:
        return tokens.primary;
    }
  }

  String _getCategoryLabel(RewardCategory c) {
    switch (c) {
      case RewardCategory.screenTime:
        return 'Screen Time';
      case RewardCategory.treats:
        return 'Treats';
      case RewardCategory.toys:
        return 'Toys';
      case RewardCategory.activities:
        return 'Activities';
      case RewardCategory.custom:
        return 'Custom';
    }
  }
}

class _AddEditRewardDialog extends StatefulWidget {
  final AppProvider provider;
  final Reward? reward;

  const _AddEditRewardDialog({required this.provider, this.reward});

  @override
  State<_AddEditRewardDialog> createState() => _AddEditRewardDialogState();
}

class _AddEditRewardDialogState extends State<_AddEditRewardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _costController = TextEditingController();
  String _icon = '🎁';
  RewardCategory _category = RewardCategory.custom;
  bool _isActive = true;

  final List<String> _icons = [
    '📱', '🎮', '🍦', '🍰', '🍫', '🍿',
    '🧸', '🎨', '🎭', '🎪', '🏰', '🚀',
    '🎬', '🎳', '🏊', '⚽', '🏀', '🎾',
    '⏰', '🛌', '📖', '🎵', '🌈', '✨',
    '💰', '💎', '🏆', '🎖️', '🥇', '🌟',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.reward != null) {
      final reward = widget.reward!;
      _titleController.text = reward.title;
      _descriptionController.text = reward.description;
      _costController.text = reward.cost.toString();
      _icon = reward.icon;
      _category = reward.category;
      _isActive = reward.isActive;
    } else {
      _costController.text = '20';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isEditing = widget.reward != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Reward' : 'Add Reward', style: AppTokens.titleLarge),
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
                    labelText: 'Title *',
                    labelStyle: AppTokens.labelLarge,
                    filled: true,
                    fillColor: tokens.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputFocusedBorder, width: 2),
                    ),
                    contentPadding: AppTokens.inputPadding,
                  ),
                  style: AppTokens.bodyLarge,
                  validator: (value) => value?.isEmpty ?? true ? 'Enter a title' : null,
                ),
                const SizedBox(height: AppTokens.spaceLg),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    labelStyle: AppTokens.labelLarge,
                    filled: true,
                    fillColor: tokens.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputFocusedBorder, width: 2),
                    ),
                    contentPadding: AppTokens.inputPadding,
                  ),
                  style: AppTokens.bodyLarge,
                  maxLines: 2,
                ),
                const SizedBox(height: AppTokens.spaceLg),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _costController,
                        decoration: InputDecoration(
                          labelText: 'Cost (points) *',
                          labelStyle: AppTokens.labelLarge,
                          filled: true,
                          fillColor: tokens.inputFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                            borderSide: BorderSide(color: tokens.inputBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                            borderSide: BorderSide(color: tokens.inputBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                            borderSide: BorderSide(color: tokens.inputFocusedBorder, width: 2),
                          ),
                          contentPadding: AppTokens.inputPadding,
                        ),
                        style: AppTokens.bodyLarge,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Required';
                          final cost = int.tryParse(value!);
                          if (cost == null || cost <= 0) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceLg),
                DropdownButtonFormField<RewardCategory>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    labelStyle: AppTokens.labelLarge,
                    filled: true,
                    fillColor: tokens.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      borderSide: BorderSide(color: tokens.inputFocusedBorder, width: 2),
                    ),
                    contentPadding: AppTokens.inputPadding,
                  ),
                  dropdownColor: tokens.card,
                  style: AppTokens.bodyLarge.copyWith(color: tokens.textPrimary),
                  items: RewardCategory.values.map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(_getCategoryLabel(c), style: AppTokens.bodyMedium),
                  )).toList(),
                  onChanged: (value) => setState(() => _category = value!),
                ),
                const SizedBox(height: AppTokens.spaceLg),
                Text('Choose Icon', style: AppTokens.titleSmall),
                const SizedBox(height: AppTokens.spaceSm),
                Wrap(
                  spacing: AppTokens.spaceSm,
                  runSpacing: AppTokens.spaceSm,
                  children: _icons.map((icon) => GestureDetector(
                    onTap: () => setState(() => _icon = icon),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      decoration: BoxDecoration(
                        color: _icon == icon
                            ? tokens.primary.withValues(alpha: 0.2)
                            : tokens.surface,
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                        border: Border.all(
                          color: _icon == icon
                              ? tokens.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(icon, style: TextStyle(fontSize: AppTokens.iconLg)),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: AppTokens.spaceLg),
                if (isEditing)
                  SwitchListTile(
                    title: Text('Active', style: AppTokens.bodyLarge),
                    value: _isActive,
                    onChanged: (value) => setState(() => _isActive = value),
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: tokens.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
      actionsPadding: AppTokens.cardMargin.copyWith(top: 0),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: AppTokens.labelLarge),
        ),
        FilledButton(
          onPressed: () => _saveReward(isEditing),
          child: Text(isEditing ? 'Save' : 'Add', style: AppTokens.labelLarge),
        ),
      ],
    );
  }

  void _saveReward(bool isEditing) {
    if (!_formKey.currentState!.validate()) return;

    final reward = Reward(
      id: isEditing ? widget.reward!.id : null,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      cost: int.parse(_costController.text),
      category: _category,
      icon: _icon,
      isActive: _isActive,
    );

    if (isEditing) {
      widget.provider.updateReward(reward);
    } else {
      widget.provider.addReward(reward);
    }
    Navigator.pop(context);
  }

  String _getCategoryLabel(RewardCategory c) {
    switch (c) {
      case RewardCategory.screenTime:
        return 'Screen Time';
      case RewardCategory.treats:
        return 'Treats';
      case RewardCategory.toys:
        return 'Toys';
      case RewardCategory.activities:
        return 'Activities';
      case RewardCategory.custom:
        return 'Custom';
    }
  }
}