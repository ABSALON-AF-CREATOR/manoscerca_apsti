import 'package:flutter/material.dart';

class HandsBrandLogo extends StatelessWidget {
  const HandsBrandLogo({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _HandsLogoPainter()),
    );
  }
}

class _HandsLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()
      ..color = const Color(0xFFEAF2FF)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(w * 0.28)),
      bgPaint,
    );

    final stroke = Paint()
      ..color = const Color(0xFF0A58CA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.085).clamp(1.8, 4.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Mano izquierda (apoyo)
    final leftHand = Path()
      ..moveTo(w * 0.16, h * 0.62)
      ..lineTo(w * 0.36, h * 0.44)
      ..quadraticBezierTo(w * 0.46, h * 0.37, w * 0.56, h * 0.46)
      ..lineTo(w * 0.46, h * 0.62)
      ..quadraticBezierTo(w * 0.34, h * 0.72, w * 0.18, h * 0.72);
    canvas.drawPath(leftHand, stroke);

    // Mano derecha (conexion / servicio)
    final rightHand = Path()
      ..moveTo(w * 0.84, h * 0.56)
      ..lineTo(w * 0.64, h * 0.39)
      ..quadraticBezierTo(w * 0.54, h * 0.32, w * 0.44, h * 0.42)
      ..lineTo(w * 0.56, h * 0.58)
      ..quadraticBezierTo(w * 0.68, h * 0.69, w * 0.82, h * 0.68);
    canvas.drawPath(rightHand, stroke);

    // Arco superior de cercania
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.30), width: w * 0.36, height: h * 0.22),
      3.4,
      2.6,
      false,
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
