import 'package:flutter/material.dart';

enum BodyZone { head, chest, leftArm, rightArm, legs, none }

class BodyZones {
  static BodyZone hitTest(Offset pos, Size size, double scale) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final headCenter = Offset(cx, cy - 80 * scale);
    if ((pos - headCenter).distance < 45 * scale) return BodyZone.head;

    final chestRect = Rect.fromCenter(
      center: Offset(cx, cy + 10 * scale),
      width: 90 * scale,
      height: 80 * scale,
    );
    if (chestRect.contains(pos)) return BodyZone.chest;

    final leftArmRect = Rect.fromCenter(
      center: Offset(cx - 55 * scale, cy + 40 * scale),
      width: 50 * scale,
      height: 120 * scale,
    );
    if (leftArmRect.contains(pos)) return BodyZone.leftArm;

    final rightArmRect = Rect.fromCenter(
      center: Offset(cx + 55 * scale, cy + 40 * scale),
      width: 50 * scale,
      height: 120 * scale,
    );
    if (rightArmRect.contains(pos)) return BodyZone.rightArm;

    final legsRect = Rect.fromCenter(
      center: Offset(cx, cy + 140 * scale),
      width: 90 * scale,
      height: 120 * scale,
    );
    if (legsRect.contains(pos)) return BodyZone.legs;

    return BodyZone.none;
  }

  static String titleFor(BodyZone zone) => switch (zone) {
        BodyZone.head => 'NEURAL CORE',
        BodyZone.chest => 'HEART / ACTIVITY',
        BodyZone.leftArm => 'LEFT APPENDAGE',
        BodyZone.rightArm => 'RIGHT APPENDAGE',
        BodyZone.legs => 'FOUNDATION',
        BodyZone.none => '',
      };

  static String descriptionFor(BodyZone zone) => switch (zone) {
        BodyZone.head => 'Top repositories and creative output',
        BodyZone.chest => 'Commit activity and coding rhythm',
        BodyZone.leftArm => 'Secondary language specialization',
        BodyZone.rightArm => 'Primary language specialization',
        BodyZone.legs => 'Account age and foundational strength',
        BodyZone.none => '',
      };
}

class BodyZoneHighlight extends StatelessWidget {
  final BodyZone zone;
  final double scale;
  final Color color;

  const BodyZoneHighlight({
    super.key,
    required this.zone,
    required this.scale,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (zone == BodyZone.none) return const SizedBox();
    return IgnorePointer(
      child: CustomPaint(
        painter: _HighlightPainter(zone: zone, scale: scale, color: color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _HighlightPainter extends CustomPainter {
  final BodyZone zone;
  final double scale;
  final Color color;

  _HighlightPainter({
    required this.zone,
    required this.scale,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final paint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final cornerPaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    Rect? rect;
    switch (zone) {
      case BodyZone.head:
        rect = Rect.fromCircle(
            center: Offset(cx, cy - 80 * scale), radius: 45 * scale);
      case BodyZone.chest:
        rect = Rect.fromCenter(
            center: Offset(cx, cy + 10 * scale),
            width: 100 * scale,
            height: 90 * scale);
      case BodyZone.leftArm:
        rect = Rect.fromCenter(
            center: Offset(cx - 55 * scale, cy + 40 * scale),
            width: 55 * scale,
            height: 130 * scale);
      case BodyZone.rightArm:
        rect = Rect.fromCenter(
            center: Offset(cx + 55 * scale, cy + 40 * scale),
            width: 55 * scale,
            height: 130 * scale);
      case BodyZone.legs:
        rect = Rect.fromCenter(
            center: Offset(cx, cy + 140 * scale),
            width: 100 * scale,
            height: 130 * scale);
      case BodyZone.none:
        return;
    }

    canvas.drawRect(rect, paint);
    _drawCorners(canvas, rect, cornerPaint);
  }

  void _drawCorners(Canvas canvas, Rect rect, Paint paint) {
    const cornerSize = 12.0;
    // top-left
    canvas.drawLine(rect.topLeft, rect.topLeft.translate(cornerSize, 0), paint);
    canvas.drawLine(rect.topLeft, rect.topLeft.translate(0, cornerSize), paint);
    // top-right
    canvas.drawLine(
        rect.topRight, rect.topRight.translate(-cornerSize, 0), paint);
    canvas.drawLine(
        rect.topRight, rect.topRight.translate(0, cornerSize), paint);
    // bottom-left
    canvas.drawLine(
        rect.bottomLeft, rect.bottomLeft.translate(cornerSize, 0), paint);
    canvas.drawLine(
        rect.bottomLeft, rect.bottomLeft.translate(0, -cornerSize), paint);
    // bottom-right
    canvas.drawLine(
        rect.bottomRight, rect.bottomRight.translate(-cornerSize, 0), paint);
    canvas.drawLine(
        rect.bottomRight, rect.bottomRight.translate(0, -cornerSize), paint);
  }

  @override
  bool shouldRepaint(_HighlightPainter old) =>
      old.zone != zone || old.scale != scale;
}
