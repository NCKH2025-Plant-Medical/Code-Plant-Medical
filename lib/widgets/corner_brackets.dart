import 'package:flutter/material.dart';

/// Painter vẽ 4 góc bo tròn [ ] cho khung ngắm camera và màn hình xác nhận ảnh
class CornerBracketsPainter extends CustomPainter {
  final Color color;
  final double length;
  final double strokeWidth;
  final double radius;

  const CornerBracketsPainter({
    this.color = Colors.white,
    this.length = 30.0,
    this.strokeWidth = 3.5,
    this.radius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;
    final l = length;
    final r = radius;

    // Top-Left corner: (0, l) -> (0, r) -> arc to (r, 0) -> (l, 0)
    final pathTL = Path()
      ..moveTo(0, l)
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r), clockwise: true)
      ..lineTo(l, 0);
    canvas.drawPath(pathTL, paint);

    // Top-Right corner: (w - l, 0) -> (w - r, 0) -> arc to (w, r) -> (w, l)
    final pathTR = Path()
      ..moveTo(w - l, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r), clockwise: true)
      ..lineTo(w, l);
    canvas.drawPath(pathTR, paint);

    // Bottom-Left corner: (0, h - l) -> (0, h - r) -> arc to (r, h) -> (l, h)
    final pathBL = Path()
      ..moveTo(0, h - l)
      ..lineTo(0, h - r)
      ..arcToPoint(Offset(r, h), radius: Radius.circular(r), clockwise: false)
      ..lineTo(l, h);
    canvas.drawPath(pathBL, paint);

    // Bottom-Right corner: (w, h - l) -> (w, h - r) -> arc to (w - r, h) -> (w - l, h)
    final pathBR = Path()
      ..moveTo(w, h - l)
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r), clockwise: true)
      ..lineTo(w - l, h);
    canvas.drawPath(pathBR, paint);
  }

  @override
  bool shouldRepaint(covariant CornerBracketsPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.length != length ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.radius != radius;
}
