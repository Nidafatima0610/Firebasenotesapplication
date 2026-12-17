import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Bespoke NoteFlow emblem featuring a gradient badge and flowing note glyph.
class NoteFlowLogo extends StatelessWidget {
  const NoteFlowLogo({
    super.key,
    this.size = 52,
    this.showWordmark = true,
    this.showTagline = false,
    this.center = false,
  });

  final double size;
  final bool showWordmark;
  final bool showTagline;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final emblem = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.28),
            blurRadius: size * 0.42,
            offset: Offset(0, size * 0.14),
          ),
        ],
      ),
      child: CustomPaint(painter: _NoteFlowGlyphPainter()),
    );

    if (!showWordmark && !showTagline) {
      return emblem;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            emblem,
            if (showWordmark) ...[
              const SizedBox(width: 12),
              Text(
                AppConstants.appName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
            ],
          ],
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          Text(
            AppConstants.tagline,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _NoteFlowGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sheetPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.96)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Minimalist rounded note sheet with folded corner accent.
    final sheetPath = Path()
      ..moveTo(w * 0.30, h * 0.26)
      ..lineTo(w * 0.60, h * 0.26)
      ..lineTo(w * 0.72, h * 0.38)
      ..lineTo(w * 0.72, h * 0.74)
      ..quadraticBezierTo(w * 0.72, h * 0.76, w * 0.70, h * 0.76)
      ..lineTo(w * 0.30, h * 0.76)
      ..quadraticBezierTo(w * 0.28, h * 0.76, w * 0.28, h * 0.74)
      ..lineTo(w * 0.28, h * 0.28)
      ..quadraticBezierTo(w * 0.28, h * 0.26, w * 0.30, h * 0.26);
    canvas.drawPath(sheetPath, sheetPaint);

    // Subtle flowing wave lines inside the sheet.
    final flowPaint = Paint()
      ..color = AppColors.lavenderSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.062
      ..strokeCap = StrokeCap.round;

    final wave1 = Path()
      ..moveTo(w * 0.39, h * 0.49)
      ..quadraticBezierTo(w * 0.46, h * 0.44, w * 0.52, h * 0.49)
      ..quadraticBezierTo(w * 0.57, h * 0.53, w * 0.61, h * 0.48);
    canvas.drawPath(wave1, flowPaint);

    final wave2 = Path()
      ..moveTo(w * 0.39, h * 0.61)
      ..lineTo(w * 0.57, h * 0.61);
    canvas.drawPath(wave2, flowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
