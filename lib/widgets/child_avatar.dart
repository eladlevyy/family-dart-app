import 'package:flutter/material.dart';
import '../design_system/tokens.dart';
import '../models/child.dart';
import '../services/avatar_storage.dart';
import '../services/io_support.dart';
import 'playful.dart';

class ProfileAvatar extends StatelessWidget {
  final String emoji;
  final String? photoPath;
  final Color color;
  final double radius;
  final bool selected;

  const ProfileAvatar({
    super.key,
    required this.emoji,
    required this.color,
    this.photoPath,
    this.radius = 30,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasPhoto = AvatarStorage.fileExists(photoPath);
    return Container(
      padding: EdgeInsets.all(selected ? 3 : 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color, Color.lerp(color, tokens.sunshine, 0.4)!],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: tokens.card,
        backgroundImage: hasPhoto ? localFileImage(photoPath!) : null,
        child: hasPhoto
            ? null
            : Text(emoji, style: TextStyle(fontSize: radius * 0.78)),
      ),
    );
  }
}

class ChildAvatar extends StatelessWidget {
  final Child child;
  final double radius;
  final VoidCallback? onTap;
  final bool showPoints;
  final bool showStreak;
  final bool selected;

  const ChildAvatar({
    super.key,
    required this.child,
    this.radius = 30,
    this.onTap,
    this.showPoints = false,
    this.showStreak = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = ProfileAvatar(
      emoji: child.avatarUrl,
      photoPath: child.photoPath,
      color: child.color,
      radius: radius,
      selected: selected,
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        if (showPoints || showStreak) ...[
          const SizedBox(height: 6),
          Text(
            child.name,
            style: AppTokens.labelLarge.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          if (showPoints) PointsChip(points: child.totalPoints, compact: true),
          if (showStreak && child.currentStreak > 0)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department, size: 14, color: child.color),
                Text(
                  '${child.currentStreak}',
                  style: AppTokens.labelSmall.copyWith(
                    color: child.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
        ],
      ],
    );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}

class ChildSelector extends StatelessWidget {
  final List<Child> children;
  final String? selectedChildId;
  final ValueChanged<String> onSelect;
  final double avatarRadius;

  const ChildSelector({
    super.key,
    required this.children,
    required this.selectedChildId,
    required this.onSelect,
    this.avatarRadius = 36,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: avatarRadius * 2 + 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: children.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final child = children[index];
          return ChildAvatar(
            child: child,
            radius: avatarRadius,
            selected: child.id == selectedChildId,
            showPoints: true,
            onTap: () => onSelect(child.id),
          );
        },
      ),
    );
  }
}
