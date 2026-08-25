import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../design_system/tokens.dart';
import '../models/chore.dart';
import '../providers/app_provider.dart';

class ChoreCelebration {
  static void completeAndCelebrate(
    BuildContext context, {
    required Chore chore,
    required VoidCallback complete,
  }) {
    final provider = context.read<AppProvider>();
    final remaining = provider
        .getPendingChoresForChild(chore.assignedTo)
        .where((c) => c.id != chore.id)
        .length;
    complete();
    if (!context.mounted) return;
    show(
      context,
      points: chore.points,
      choreTitle: chore.title,
      allDone: remaining == 0,
    );
  }

  static void show(
    BuildContext context, {
    required int points,
    String choreTitle = '',
    bool allDone = false,
  }) {
    HapticFeedback.mediumImpact();
    final overlay = Overlay.of(context, rootOverlay: true);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _CelebrationLayer(
        points: points,
        choreTitle: choreTitle,
        allDone: allDone,
        reducedMotion: MediaQuery.disableAnimationsOf(context),
        onFinished: () {
          if (entry.mounted) entry.remove();
        },
      ),
    );
    overlay.insert(entry);
  }
}

enum _BurstKind { star, rect, circle, ribbon }

class _Particle {
  _Particle({
    required this.kind,
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
    required this.spin,
    required this.rise,
  });

  final _BurstKind kind;
  final double angle;
  final double speed;
  final double size;
  final Color color;
  final double spin;
  final double rise;
}

class _CelebrationLayer extends StatefulWidget {
  final int points;
  final String choreTitle;
  final bool allDone;
  final bool reducedMotion;
  final VoidCallback onFinished;

  const _CelebrationLayer({
    required this.points,
    required this.choreTitle,
    required this.allDone,
    required this.reducedMotion,
    required this.onFinished,
  });

  @override
  State<_CelebrationLayer> createState() => _CelebrationLayerState();
}

class _CelebrationLayerState extends State<_CelebrationLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    final colors = AppTokens.kidPalette;
    _particles = List.generate(widget.allDone ? 64 : 48, (i) {
      return _Particle(
        kind: _BurstKind.values[i % _BurstKind.values.length],
        angle: _random.nextDouble() * pi * 2,
        speed: 90 + _random.nextDouble() * 280,
        size: 10 + _random.nextDouble() * 16,
        color: colors[i % colors.length],
        spin: (_random.nextDouble() - 0.5) * 10,
        rise: 40 + _random.nextDouble() * 120,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: widget.reducedMotion
          ? const Duration(milliseconds: 1800)
          : AppTokens.motionCelebrate,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onFinished();
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.35, curve: Curves.elasticOut),
    );
    final count = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.08, 0.45, curve: Curves.easeOutCubic),
    );
    final fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.82, 1, curve: Curves.easeOut),
    );

    return Positioned.fill(
      child: GestureDetector(
        onTap: widget.onFinished,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final shownPoints = (widget.points * count.value).round();
            return Opacity(
              opacity: 1 - fade.value,
              child: Material(
                color: const Color(0xCC2B0A3D),
                child: Stack(
                  children: [
                    if (!widget.reducedMotion)
                      CustomPaint(
                        size: MediaQuery.sizeOf(context),
                        painter: _PartyPainter(
                          progress: _controller.value,
                          particles: _particles,
                        ),
                      ),
                    Center(
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.55, end: 1).animate(pop),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 28),
                          padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFFFF7D6),
                                Color(0xFFFFE0F0),
                                Color(0xFFE4FFF6),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(
                                color: AppTokens.primary.withValues(alpha: 0.45),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.allDone ? 'ALL CHORES DONE!' : 'YOU DID IT!',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.fredoka(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.primary,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Icon(
                                widget.allDone
                                    ? Icons.emoji_events_rounded
                                    : Icons.celebration_rounded,
                                size: 56,
                                color: AppTokens.sunshine,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'YOU GOT',
                                style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF5A3A20),
                                ),
                              ),
                              Text(
                                '+$shownPoints',
                                style: GoogleFonts.fredoka(
                                  fontSize: 84,
                                  height: 1,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.sunshine,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x66FF3D6E),
                                      offset: Offset(0, 6),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTokens.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  shownPoints == 1 ? 'POINT' : 'POINTS',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                              if (widget.choreTitle.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                Text(
                                  widget.choreTitle,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.nunito(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF5A3A20),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PartyPainter extends CustomPainter {
  final double progress;
  final List<_Particle> particles;

  _PartyPainter({required this.progress, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height / 2.15);
    final t = Curves.easeOutCubic.transform(progress.clamp(0, 1));

    for (var i = 0; i < 3; i++) {
      final ringT = (progress * 1.4 - i * 0.12).clamp(0.0, 1.0);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 - i * 1.4
        ..color = AppTokens.kidPalette[i].withValues(alpha: (1 - ringT) * 0.55);
      canvas.drawCircle(origin, 40 + ringT * 220, paint);
    }

    for (final p in particles) {
      final dx = cos(p.angle) * p.speed * t;
      final dy = sin(p.angle) * p.speed * t + p.rise * t * t;
      final pos = origin + Offset(dx, dy);
      final paint = Paint()..color = p.color.withValues(alpha: 1 - progress * 0.25);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * t);
      switch (p.kind) {
        case _BurstKind.star:
          _drawStar(canvas, p.size, paint);
        case _BurstKind.rect:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.45),
              const Radius.circular(3),
            ),
            paint,
          );
        case _BurstKind.circle:
          canvas.drawCircle(Offset.zero, p.size / 2.2, paint);
        case _BurstKind.ribbon:
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: p.size * 0.4, height: p.size * 1.3),
            paint,
          );
      }
      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, double size, Paint paint) {
    final path = Path();
    final outer = size / 2;
    final inner = outer * 0.42;
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner;
      final a = -pi / 2 + i * pi / 5;
      final point = Offset(cos(a) * r, sin(a) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PartyPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
