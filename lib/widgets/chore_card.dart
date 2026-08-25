import 'package:flutter/material.dart';
import '../design_system/tokens.dart';
import '../models/chore.dart';
import '../models/child.dart';
import 'celebration.dart';
import 'playful.dart';

class ChoreCard extends StatelessWidget {
  final Chore chore;
  final Child? child;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onUncomplete;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final bool showChildName;
  final bool isChildView;

  const ChoreCard({
    super.key,
    required this.chore,
    this.child,
    this.onTap,
    this.onComplete,
    this.onUncomplete,
    this.onDelete,
    this.onEdit,
    this.showChildName = false,
    this.isChildView = false,
  });

  Color _statusColor(AppTokensBase tokens) {
    if (chore.isOverdue && chore.status != ChoreStatus.completed) {
      return tokens.overdue;
    }
    switch (chore.status) {
      case ChoreStatus.completed:
        return tokens.completed;
      case ChoreStatus.inProgress:
        return tokens.inProgress;
      case ChoreStatus.overdue:
        return tokens.overdue;
      case ChoreStatus.pending:
        return tokens.pending;
    }
  }

  String _statusLabel() {
    if (chore.isOverdue && chore.status != ChoreStatus.completed) return 'Overdue';
    switch (chore.status) {
      case ChoreStatus.completed:
        return 'Done';
      case ChoreStatus.inProgress:
        return 'In progress';
      case ChoreStatus.overdue:
        return 'Overdue';
      case ChoreStatus.pending:
        return 'To do';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final accent = child?.color ?? AppTokens.kidColor(chore.title);
    final statusColor = _statusColor(tokens);
    final done = chore.status == ChoreStatus.completed;

    return SoftCard(
      onTap: onTap,
      accentColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CheckButton(
                done: done,
                color: done ? tokens.completed : accent,
                onPressed: done ? onUncomplete : () => _finishChore(context),
              ),
              const SizedBox(width: AppTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chore.title,
                      style: AppTokens.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? tokens.textMuted : tokens.textPrimary,
                      ),
                    ),
                    if (chore.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        chore.description,
                        style: AppTokens.bodySmall.copyWith(color: tokens.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              PointsChip(points: chore.points, compact: true),
            ],
          ),
          const SizedBox(height: AppTokens.spaceMd),
          Wrap(
            spacing: AppTokens.spaceSm,
            runSpacing: AppTokens.spaceSm,
            children: [
              _MetaChip(label: _statusLabel(), color: statusColor),
              _MetaChip(label: chore.frequencyLabel, color: tokens.accent),
              if (showChildName && child != null)
                _MetaChip(label: '${child!.avatarUrl} ${child!.name}', color: tokens.secondary),
              if (chore.dueDate != null)
                _MetaChip(
                  label: '${chore.dueDate!.month}/${chore.dueDate!.day}',
                  color: chore.isOverdue && !done ? tokens.overdue : tokens.info,
                ),
            ],
          ),
          if (onEdit != null || onDelete != null) ...[
            const SizedBox(height: AppTokens.spaceMd),
            Row(
              children: [
                if (onEdit != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                if (onEdit != null && onDelete != null)
                  const SizedBox(width: AppTokens.spaceSm),
                if (onDelete != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDelete,
                      icon: Icon(Icons.delete_outline, color: tokens.error),
                      label: Text(
                        'Delete',
                        style: AppTokens.labelLarge.copyWith(color: tokens.error),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tokens.error,
                        side: BorderSide(color: tokens.error),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (isChildView && onComplete != null && !done) ...[
            const SizedBox(height: AppTokens.spaceMd),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _finishChore(context),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('I did it!'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _finishChore(BuildContext context) {
    if (onComplete == null) return;
    ChoreCelebration.completeAndCelebrate(
      context,
      chore: chore,
      complete: onComplete!,
    );
  }
}

class _CheckButton extends StatelessWidget {
  final bool done;
  final Color color;
  final VoidCallback? onPressed;

  const _CheckButton({required this.done, required this.color, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: done ? 1 : 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: AnimatedScale(
          scale: done ? 1.12 : 1,
          duration: AppTokens.motionMedium,
          curve: Curves.elasticOut,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              done ? Icons.check_rounded : Icons.circle_outlined,
              color: done ? Colors.white : color,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MetaChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Text(
        label,
        style: AppTokens.labelSmall.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

Future<bool> confirmDeleteChore(BuildContext context, Chore chore) async {
  final tokens = context.tokens;
  final ok = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialogContext) => AlertDialog(
      title: Text('Delete ${chore.title}?'),
      content: Text(
        chore.isRecurring
            ? 'This repeating chore will stop coming back.'
            : 'This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext, rootNavigator: true).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: tokens.error),
          onPressed: () => Navigator.of(dialogContext, rootNavigator: true).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return ok == true;
}
