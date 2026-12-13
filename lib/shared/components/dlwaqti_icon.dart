import 'dart:math' as math;

import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:flutter/material.dart';

/// Creative, identity-led icon treatment for Dlwaqti: a teal→amber
/// duotone gradient squircle carrying a white glyph, with the small
/// amber «عاجل» dot from the app icon perched on its corner.
/// No icon packages — drawn with containers and [CustomPaint] only.
class DlwaqtiIconBadge extends StatelessWidget {
  const DlwaqtiIconBadge({
    super.key,
    required this.icon,
    this.size = 42,
    this.showDot = true,
    this.gradient,
  });

  final IconData icon;
  final double size;
  final bool showDot;

  /// Optional duotone override; defaults to teal→amber identity gradient.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.34),
              gradient: gradient ??
                  LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [palette.primary, palette.amber],
                    stops: const [0.25, 1.15],
                  ),
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.28),
                  blurRadius: size * 0.22,
                  offset: Offset(0, size * 0.08),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: size * 0.52, color: Colors.white),
          ),
          if (showDot)
            PositionedDirectional(
              top: -size * 0.04,
              end: -size * 0.04,
              child: Container(
                width: size * 0.26,
                height: size * 0.26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.breakingRed,
                  border: Border.all(
                    color: palette.background,
                    width: size * 0.045,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Scalloped confirmation seal — the «أكدته مصادر» stamp. A custom-painted
/// rosette in identity teal with a white check, instead of a plain
/// verified glyph.
class DlwaqtiSeal extends StatelessWidget {
  const DlwaqtiSeal({super.key, this.size = 18, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SealPainter(color ?? palette.primary),
        child:
            Icon(Icons.check_rounded, size: size * 0.62, color: Colors.white),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2;
    final inner = outer * 0.82;
    const lobes = 9;
    final path = Path();
    for (var i = 0; i <= lobes * 2; i++) {
      final angle = (i / (lobes * 2)) * math.pi * 2 - math.pi / 2;
      final radius = i.isEven ? outer : inner;
      final point =
          center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, const Color(0xFFF2A93B)],
          stops: const [0.35, 1.3],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_SealPainter oldDelegate) => oldDelegate.color != color;
}
