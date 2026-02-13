import 'package:flutter/material.dart';

class ButterflyIcon extends StatelessWidget {
  final Color color;
  final double size;

  const ButterflyIcon({
    super.key,
    required this.color,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ButterflyPainter(color: color),
    );
  }
}

class _ButterflyPainter extends CustomPainter {
  final Color color;

  _ButterflyPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Cuerpo de la mariposa (vertical)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: size.width * 0.08,
        height: size.height * 0.5,
      ),
      paint,
    );

    // Ala superior izquierda
    final upperLeftPath = Path()
      ..moveTo(centerX, centerY - size.height * 0.1)
      ..quadraticBezierTo(
        centerX - size.width * 0.3,
        centerY - size.height * 0.15,
        centerX - size.width * 0.4,
        centerY - size.height * 0.05,
      )
      ..quadraticBezierTo(
        centerX - size.width * 0.35,
        centerY + size.height * 0.05,
        centerX - size.width * 0.2,
        centerY + size.height * 0.1,
      )
      ..quadraticBezierTo(
        centerX - size.width * 0.15,
        centerY + size.height * 0.05,
        centerX,
        centerY - size.height * 0.05,
      )
      ..close();

    canvas.drawPath(upperLeftPath, paint);

    // Ala superior derecha
    final upperRightPath = Path()
      ..moveTo(centerX, centerY - size.height * 0.1)
      ..quadraticBezierTo(
        centerX + size.width * 0.3,
        centerY - size.height * 0.15,
        centerX + size.width * 0.4,
        centerY - size.height * 0.05,
      )
      ..quadraticBezierTo(
        centerX + size.width * 0.35,
        centerY + size.height * 0.05,
        centerX + size.width * 0.2,
        centerY + size.height * 0.1,
      )
      ..quadraticBezierTo(
        centerX + size.width * 0.15,
        centerY + size.height * 0.05,
        centerX,
        centerY - size.height * 0.05,
      )
      ..close();

    canvas.drawPath(upperRightPath, paint);

    // Ala inferior izquierda
    final lowerLeftPath = Path()
      ..moveTo(centerX, centerY + size.height * 0.1)
      ..quadraticBezierTo(
        centerX - size.width * 0.25,
        centerY + size.height * 0.15,
        centerX - size.width * 0.3,
        centerY + size.height * 0.3,
      )
      ..quadraticBezierTo(
        centerX - size.width * 0.25,
        centerY + size.height * 0.35,
        centerX - size.width * 0.15,
        centerY + size.height * 0.25,
      )
      ..quadraticBezierTo(
        centerX - size.width * 0.1,
        centerY + size.height * 0.2,
        centerX,
        centerY + size.height * 0.1,
      )
      ..close();

    canvas.drawPath(lowerLeftPath, paint);

    // Ala inferior derecha
    final lowerRightPath = Path()
      ..moveTo(centerX, centerY + size.height * 0.1)
      ..quadraticBezierTo(
        centerX + size.width * 0.25,
        centerY + size.height * 0.15,
        centerX + size.width * 0.3,
        centerY + size.height * 0.3,
      )
      ..quadraticBezierTo(
        centerX + size.width * 0.25,
        centerY + size.height * 0.35,
        centerX + size.width * 0.15,
        centerY + size.height * 0.25,
      )
      ..quadraticBezierTo(
        centerX + size.width * 0.1,
        centerY + size.height * 0.2,
        centerX,
        centerY + size.height * 0.1,
      )
      ..close();

    canvas.drawPath(lowerRightPath, paint);

    // Detalles decorativos en las alas (círculos pequeños)
    final detailPaint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // Círculo en ala superior izquierda
    canvas.drawCircle(
      Offset(centerX - size.width * 0.25, centerY - size.height * 0.05),
      size.width * 0.04,
      detailPaint,
    );

    // Círculo en ala superior derecha
    canvas.drawCircle(
      Offset(centerX + size.width * 0.25, centerY - size.height * 0.05),
      size.width * 0.04,
      detailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}






