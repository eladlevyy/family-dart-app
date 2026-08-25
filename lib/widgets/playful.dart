import 'package:flutter/material.dart';
import '../design_system/tokens.dart';

class PlayfulBackground extends StatelessWidget {
  final Widget child;

  const PlayfulBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tokens.surface,
                  Color.lerp(tokens.primary, tokens.surface, 0.88)!,
                  Color.lerp(tokens.accent, tokens.surface, 0.9)!,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -60,
          right: -40,
          child: _Blob(color: tokens.primary.withValues(alpha: 0.12), size: 180),
        ),
        Positioned(
          top: 120,
          left: -50,
          child: _Blob(color: tokens.secondary.withValues(alpha: 0.12), size: 140),
        ),
        Positioned(
          bottom: 80,
          right: -30,
          child: _Blob(color: tokens.accent.withValues(alpha: 0.1), size: 160),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;

  const _Blob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class EmptyHero extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? color;
  final Widget? action;

  const EmptyHero({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tint = color ?? tokens.primary;
    return Center(
      child: Padding(
        padding: AppTokens.screenPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: AppTokens.iconXl * 1.4, color: tint),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Text(
              title,
              style: AppTokens.headlineSmall.copyWith(color: tokens.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              subtitle,
              style: AppTokens.bodyMedium.copyWith(color: tokens.textMuted),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: AppTokens.spaceXl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class PointsChip extends StatelessWidget {
  final int points;
  final bool compact;

  const PointsChip({super.key, required this.points, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppTokens.spaceSm : AppTokens.spaceMd,
        vertical: compact ? 2 : AppTokens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: tokens.sunshine.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: compact ? 14 : 18, color: tokens.sunshine),
          const SizedBox(width: 4),
          Text(
            '$points',
            style: (compact ? AppTokens.labelSmall : AppTokens.labelLarge).copyWith(
              color: tokens.sunshine,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? accentColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const SoftCard({
    super.key,
    required this.child,
    this.onTap,
    this.accentColor,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(AppTokens.radiusLg);
    final body = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (accentColor != null)
            Container(width: 8, color: accentColor),
          Expanded(
            child: Padding(
              padding: padding ?? AppTokens.cardPadding,
              child: child,
            ),
          ),
        ],
      ),
    );
    return Container(
      margin: margin ?? AppTokens.cardMargin,
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: radius,
        boxShadow: tokens.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        borderRadius: radius,
        child: onTap == null
            ? body
            : InkWell(
                onTap: onTap,
                child: body,
              ),
      ),
    );
  }
}

class ProgressBanner extends StatelessWidget {
  final int done;
  final int total;
  final String title;
  final String subtitle;

  const ProgressBanner({
    super.key,
    required this.done,
    required this.total,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final progress = total == 0 ? 0.0 : done / total;
    return Container(
      margin: const EdgeInsets.only(bottom: AppTokens.spaceLg),
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tokens.primary, Color.lerp(tokens.primary, tokens.accent, 0.45)!],
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTokens.titleLarge.copyWith(
              color: tokens.textOnPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppTokens.spaceXs),
          Text(
            subtitle,
            style: AppTokens.bodyMedium.copyWith(
              color: tokens.textOnPrimary.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: AppTokens.spaceMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.28),
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Text(
            total == 0 ? 'Nothing on the board yet' : '$done of $total done',
            style: AppTokens.labelMedium.copyWith(color: tokens.textOnPrimary),
          ),
        ],
      ),
    );
  }
}
