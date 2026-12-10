import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A square frame whose border traces itself in as [progress] advances
/// (0.0-1.0) - the CapCut-style "this is actually encoding" indicator,
/// instead of a spinner that looks the same whether 2% or 90% done.
class SquareProgressBorder extends StatelessWidget {
  const SquareProgressBorder({
    super.key,
    required this.progress,
    this.size = 170,
    this.strokeWidth = 4,
    this.radius = 20,
    this.color = AppTheme.coralPrimary,
    this.trackColor = AppTheme.chipNeutral,
    this.child,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final double radius;
  final Color color;
  final Color trackColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _BorderTracePainter(
              progress: progress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              radius: radius,
              color: color,
              trackColor: trackColor,
            ),
          ),
          if (child != null) Padding(padding: const EdgeInsets.all(18), child: child),
        ],
      ),
    );
  }
}

class _BorderTracePainter extends CustomPainter {
  _BorderTracePainter({
    required this.progress,
    required this.strokeWidth,
    required this.radius,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final double radius;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    canvas.drawPath(
      path,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0) return;

    final metric = path.computeMetrics().first;
    final traced = metric.extractPath(0, metric.length * progress);

    canvas.drawPath(
      traced,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BorderTracePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
