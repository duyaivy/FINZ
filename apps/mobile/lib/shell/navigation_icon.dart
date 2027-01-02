import 'package:material_ui/material_ui.dart';

/// Original #grid nav strokes, painted by Flutter rather than a web/SVG view.
class FinzNavigationIcon extends StatelessWidget {
  const FinzNavigationIcon(this.index, {super.key});
  final int index;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 25,
    height: 25,
    child: CustomPaint(
      painter: _NavigationPainter(
        index,
        IconTheme.of(context).color ?? FinzDesignInk.value,
      ),
    ),
  );
}

abstract final class FinzDesignInk {
  static const value = Color(0xff715946);
}

class _NavigationPainter extends CustomPainter {
  const _NavigationPainter(this.index, this.color);
  final int index;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final path = Path();
    switch (index) {
      case 0:
        path.moveTo(3, 10);
        path.lineTo(12, 3);
        path.lineTo(21, 10);
        path.lineTo(21, 21);
        path.lineTo(15, 21);
        path.lineTo(15, 14);
        path.lineTo(9, 14);
        path.lineTo(9, 21);
        path.lineTo(3, 21);
        path.close();
      case 1:
        for (final c in [
          const Offset(7, 8),
          const Offset(17, 8),
          const Offset(12, 16.66),
        ]) {
          path.moveTo(c.dx, c.dy - 5.77);
          path.lineTo(c.dx + 5, c.dy - 2.885);
          path.lineTo(c.dx + 5, c.dy + 2.885);
          path.lineTo(c.dx, c.dy + 5.77);
          path.lineTo(c.dx - 5, c.dy + 2.885);
          path.lineTo(c.dx - 5, c.dy - 2.885);
          path.close();
        }
      case 2:
        path.moveTo(3, 8);
        path.lineTo(3, 5);
        path.quadraticBezierTo(3, 3, 5, 3);
        path.lineTo(8, 3);
        path.moveTo(16, 3);
        path.lineTo(19, 3);
        path.quadraticBezierTo(21, 3, 21, 5);
        path.lineTo(21, 8);
        path.moveTo(21, 16);
        path.lineTo(21, 19);
        path.quadraticBezierTo(21, 21, 19, 21);
        path.lineTo(16, 21);
        path.moveTo(8, 21);
        path.lineTo(5, 21);
        path.quadraticBezierTo(3, 21, 3, 19);
        path.lineTo(3, 16);
        path.moveTo(2, 12);
        path.lineTo(22, 12);
        path.moveTo(8, 8);
        path.lineTo(16, 8);
        path.moveTo(8, 16);
        path.lineTo(14, 16);
      case 3:
        path.moveTo(6, 3);
        path.lineTo(14, 3);
        path.quadraticBezierTo(18, 3, 18, 7);
        path.lineTo(18, 10);
        path.quadraticBezierTo(18, 14, 14, 14);
        path.lineTo(8, 14);
        path.lineTo(3, 17);
        path.lineTo(3, 13);
        path.quadraticBezierTo(2, 13, 2, 10);
        path.lineTo(2, 7);
        path.quadraticBezierTo(2, 3, 6, 3);
        path.moveTo(21, 9);
        path.quadraticBezierTo(22, 10, 22, 12);
        path.lineTo(22, 15);
        path.quadraticBezierTo(22, 18, 20, 18);
        path.lineTo(20, 21);
        path.lineTo(15, 18);
        path.lineTo(11, 18);
        path.quadraticBezierTo(9, 18, 8, 17);
        path.moveTo(7, 8.5);
        path.lineTo(13, 8.5);
      default:
        for (final x in [4.0, 12.0, 20.0]) {
          canvas.drawCircle(Offset(x, 12), 1.7, Paint()..color = color);
        }
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_NavigationPainter oldDelegate) =>
      oldDelegate.index != index || oldDelegate.color != color;
}
