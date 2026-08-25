import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system/tokens.dart';
import '../models/chore.dart';
import '../models/child.dart';
import '../providers/app_provider.dart';
import '../widgets/chore_card.dart';
import '../widgets/child_avatar.dart';

class ChoreManagementScreen extends StatefulWidget {
  const ChoreManagementScreen({super.key});

  @override
  State<ChoreManagementScreen> createState() => _ChoreManagementScreenState();
}

class _ChoreManagementScreenState extends State<ChoreManagementScreen> {
  ChoreFrequency? _filterFrequency;
  ChoreStatus? _filterStatus;
  String? _filterChildId;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final filteredChores = _getFilteredChores(provider);

        return Scaffold(
          backgroundColor: tokens.surface,
          appBar: AppBar(
            title: Text('Manage Chores', style: AppTokens.titleLarge),
            backgroundColor: tokens.surface,
            foregroundColor: tokens.textPrimary,
            elevation: 0,
            actions: [
              IconButton(
                tooltip: 'Clear done one-time chores',
                onPressed: () => _clearDoneChores(context, provider),
                icon: Icon(Icons.cleaning_services_outlined, color: tokens.textPrimary),
              ),
              PopupMenuButton<ChoreFrequency?>(
                icon: Icon(Icons.filter_list, size: AppTokens.iconMd, color: tokens.textPrimary),
                onSelected: (value) {
                  setState(() => _filterFrequency = value);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: null,
                    child: Text('All Frequencies', style: AppTokens.bodyMedium),
                  ),
                  ...ChoreFrequency.values.map((f) => PopupMenuItem(
                    value: f,
                    child: Text(_getFrequencyLabel(f), style: AppTokens.bodyMedium),
                  )),
                ],
              ),
              PopupMenuButton<ChoreStatus?>(
                onSelected: (value) {
                  setState(() => _filterStatus = value);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: null,
                    child: Text('All Statuses', style: AppTokens.bodyMedium),
                  ),
                  ...ChoreStatus.values.map((s) => PopupMenuItem(
                    value: s,
                    child: Text(_getStatusLabel(s), style: AppTokens.bodyMedium),
                  )),
                ],
              ),
              PopupMenuButton<String?>(
                onSelected: (value) {
                  setState(() => _filterChildId = value);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: null,
                    child: Text('All Children', style: AppTokens.bodyMedium),
                  ),
                  ...provider.children.map((child) => PopupMenuItem(
                    value: child.id,
                    child: Row(
                      children: [
                        ProfileAvatar(
                          emoji: child.avatarUrl,
                          photoPath: child.photoPath,
                          color: child.color,
                          radius: 12,
                        ),
                        const SizedBox(width: AppTokens.spaceSm),
                        Text(child.name, style: AppTokens.bodyMedium),
                      ],
                    ),
                  )),
                ],
              ),
            ],
          ),
          body: filteredChores.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: AppTokens.screenPadding,
                  itemCount: filteredChores.length,
                  itemBuilder: (context, index) {
                    final chore = filteredChores[index];
                    final child = provider.getChild(chore.assignedTo);
                    return ChoreCard(
                      chore: chore,
                      child: child,
                      onEdit: () => _showEditChoreDialog(context, provider, chore),
                      onDelete: () => _deleteChore(context, provider, chore),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddChoreDialog(context, provider),
            backgroundColor: tokens.primary,
            foregroundColor: tokens.textOnPrimary,
            child: Icon(Icons.add, size: AppTokens.iconMd),
          ),
        );
      },
    );
  }

  List<Chore> _getFilteredChores(AppProvider provider) {
    var chores = List<Chore>.from(provider.chores);

    if (_filterFrequency != null) {
      chores = chores.where((c) => c.frequency == _filterFrequency).toList();
    }

    if (_filterStatus != null) {
      chores = chores.where((c) => c.status == _filterStatus).toList();
    }

    if (_filterChildId != null) {
      chores = chores.where((c) => c.assignedTo == _filterChildId).toList();
    }

    // Sort by creation date, newest first
    chores.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return chores;
  }

  Widget _buildEmptyState(BuildContext context) {
    final tokens = context.tokens;
    final hasFilters = _filterFrequency != null || _filterStatus != null || _filterChildId != null;

    return Center(
      child: Padding(
        padding: AppTokens.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: AppTokens.iconXl * 2,
              color: tokens.divider.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Text(
              'No chores found',
              style: AppTokens.headlineSmall.copyWith(
                color: tokens.textPrimary.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              hasFilters
                  ? 'Try adjusting your filters'
                  : 'Tap + to add your first chore!',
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

  Future<void> _deleteChore(BuildContext context, AppProvider provider, Chore chore) async {
    final ok = await confirmDeleteChore(context, chore);
    if (!ok || !context.mounted) return;
    await provider.deleteChore(chore.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${chore.title}'),
        backgroundColor: context.tokens.success,
      ),
    );
  }

  Future<void> _clearDoneChores(BuildContext context, AppProvider provider) async {
    final count = provider.chores
        .where((c) => c.status == ChoreStatus.completed && c.frequency == ChoreFrequency.oneTime)
        .length;
    if (count == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No one-time done chores to clear. Repeating chores come back on their own.'),
          backgroundColor: context.tokens.info,
        ),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear done chores?'),
        content: Text('Delete $count completed one-time chore${count == 1 ? '' : 's'}? Repeating chores are kept.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear done'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final removed = await provider.deleteCompletedOneTimeChores();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed $removed done chore${removed == 1 ? '' : 's'}'),
        backgroundColor: context.tokens.success,
      ),
    );
  }

  void _showAddChoreDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => _AddEditChoreDialog(provider: provider),
    );
  }

  void _showEditChoreDialog(BuildContext context, AppProvider provider, Chore chore) {
    showDialog(
      context: context,
      builder: (context) => _AddEditChoreDialog(provider: provider, chore: chore),
    );
  }

  String _getFrequencyLabel(ChoreFrequency f) {
    switch (f) {
      case ChoreFrequency.daily:
        return 'Every day';
      case ChoreFrequency.weekly:
        return 'Every week';
      case ChoreFrequency.monthly:
        return 'Every month';
      case ChoreFrequency.oneTime:
        return 'One-time';
    }
  }

  String _getStatusLabel(ChoreStatus s) {
    switch (s) {
      case ChoreStatus.pending:
        return 'Pending';
      case ChoreStatus.inProgress:
        return 'In Progress';
      case ChoreStatus.completed:
        return 'Completed';
      case ChoreStatus.overdue:
        return 'Overdue';
    }
  }
}

class _AddEditChoreDialog extends StatefulWidget {
  final AppProvider provider;
  final Chore? chore;

  const _AddEditChoreDialog({required this.provider, this.chore});

  @override
  State<_AddEditChoreDialog> createState() => _AddEditChoreDialogState();
}

class _AddEditChoreDialogState extends State<_AddEditChoreDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pointsController = TextEditingController();
  Child? _selectedChild;
  ChoreFrequency _frequency = ChoreFrequency.daily;
  DateTime? _dueDate;
  ChoreStatus _status = ChoreStatus.pending;

  @override
  void initState() {
    super.initState();
    if (widget.chore != null) {
      final chore = widget.chore!;
      _titleController.text = chore.title;
      _descriptionController.text = chore.description;
      _pointsController.text = chore.points.toString();
      _frequency = chore.frequency;
      _dueDate = chore.dueDate;
      _status = chore.status;
      _selectedChild = widget.provider.getChild(chore.assignedTo);
    } else {
      _pointsController.text = '5';
      final now = DateTime.now();
      _dueDate = DateTime(now.year, now.month, now.day, 18);
    }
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
    final tokens = context.tokens;
    final children = widget.provider.children;
    final isEditing = widget.chore != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Chore' : 'Add Chore', style: AppTokens.titleLarge),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (children.isEmpty)
                  Padding(
                    padding: AppTokens.cardPadding,
                    child: Text(
                      'Add children first in settings',
                      style: AppTokens.bodyMedium.copyWith(color: tokens.warning),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  DropdownButtonFormField<Child>(
                    initialValue: _selectedChild,
                    decoration: InputDecoration(
                      labelText: 'Assign to *',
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
                    items: children.map((child) => DropdownMenuItem(
                      value: child,
                      child: Row(
                        children: [
                          ProfileAvatar(
                            emoji: child.avatarUrl,
                            photoPath: child.photoPath,
                            color: child.color,
                            radius: 16,
                          ),
                          const SizedBox(width: AppTokens.spaceSm),
                          Text(child.name, style: AppTokens.bodyLarge),
                        ],
                      ),
                    )).toList(),
                    onChanged: (value) => setState(() => _selectedChild = value),
                    validator: (value) => value == null ? 'Select a child' : null,
                  ),
                const SizedBox(height: AppTokens.spaceLg),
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
                        controller: _pointsController,
                        decoration: InputDecoration(
                          labelText: 'Points *',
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
                          final points = int.tryParse(value!);
                          if (points == null || points <= 0) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceLg),
                DropdownButtonFormField<ChoreFrequency>(
                  initialValue: _frequency,
                  decoration: InputDecoration(
                    labelText: 'Frequency',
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
                  items: ChoreFrequency.values.map((f) => DropdownMenuItem(
                    value: f,
                    child: Text(_getFrequencyLabel(f), style: AppTokens.bodyMedium),
                  )).toList(),
                  onChanged: (value) => setState(() => _frequency = value!),
                ),
                const SizedBox(height: AppTokens.spaceXs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _frequency.hint,
                    style: AppTokens.bodySmall.copyWith(color: tokens.textMuted),
                  ),
                ),
                if (isEditing) ...[
                  const SizedBox(height: AppTokens.spaceLg),
                  DropdownButtonFormField<ChoreStatus>(
                    initialValue: _status,
                    decoration: InputDecoration(
                      labelText: 'Status',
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
                    items: ChoreStatus.values.map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(_getStatusLabel(s), style: AppTokens.bodyMedium),
                    )).toList(),
                    onChanged: (value) => setState(() => _status = value!),
                  ),
                  const SizedBox(height: AppTokens.spaceLg),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Due Date', style: AppTokens.titleSmall),
                    subtitle: Text(
                      _dueDate != null
                          ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                          : 'No due date',
                      style: AppTokens.bodyMedium.copyWith(color: tokens.textPrimary.withValues(alpha: 0.6)),
                    ),
                    trailing: Icon(Icons.calendar_today, size: AppTokens.iconSm, color: tokens.primary),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.fromSeed(
                                seedColor: tokens.primary,
                                brightness: Theme.of(context).brightness,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setState(() => _dueDate = picked);
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actionsPadding: AppTokens.cardMargin.copyWith(top: 0),
      actions: [
        if (isEditing)
          TextButton(
            onPressed: () async {
              final ok = await confirmDeleteChore(context, widget.chore!);
              if (!ok || !context.mounted) return;
              await widget.provider.deleteChore(widget.chore!.id);
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: Text('Delete', style: AppTokens.labelLarge.copyWith(color: tokens.error)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: AppTokens.labelLarge),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              if (_selectedChild == null) return;

              if (isEditing) {
                widget.provider.updateChore(
                  widget.chore!.copyWith(
                    title: _titleController.text.trim(),
                    description: _descriptionController.text.trim(),
                    points: int.parse(_pointsController.text),
                    frequency: _frequency,
                    status: _status,
                    dueDate: _dueDate,
                    assignedTo: _selectedChild!.id,
                  ),
                );
              } else {
                widget.provider.addChore(
                  Chore(
                    title: _titleController.text.trim(),
                    description: _descriptionController.text.trim(),
                    points: int.parse(_pointsController.text),
                    frequency: _frequency,
                    assignedTo: _selectedChild!.id,
                    dueDate: _dueDate ??
                        (_frequency == ChoreFrequency.oneTime
                            ? null
                            : DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 18)),
                  ),
                );
              }
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(isEditing ? 'Chore updated!' : 'Chore added!'),
                  backgroundColor: tokens.success,
                ),
              );
            }
          },
          child: Text(isEditing ? 'Save' : 'Add', style: AppTokens.labelLarge),
        ),
      ],
    );
  }

  String _getFrequencyLabel(ChoreFrequency f) {
    switch (f) {
      case ChoreFrequency.daily:
        return 'Every day';
      case ChoreFrequency.weekly:
        return 'Every week';
      case ChoreFrequency.monthly:
        return 'Every month';
      case ChoreFrequency.oneTime:
        return 'One-time';
    }
  }

  String _getStatusLabel(ChoreStatus s) {
    switch (s) {
      case ChoreStatus.pending:
        return 'Pending';
      case ChoreStatus.inProgress:
        return 'In Progress';
      case ChoreStatus.completed:
        return 'Completed';
      case ChoreStatus.overdue:
        return 'Overdue';
    }
  }
}