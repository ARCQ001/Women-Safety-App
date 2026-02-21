import 'package:flutter/material.dart';

class ZyguardLogo extends StatelessWidget {
  final double size;
  final Color? color;
  
  const ZyguardLogo({
    super.key,
    this.size = 120,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667EEA),
            Color(0xFF764BA2),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.225),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: CustomPaint(
        painter: ZyguardLogoPainter(),
        size: Size(size, size),
      ),
    );
  }
}

class ZyguardLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Shield shape
    final shieldPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final shieldPath = Path();
    shieldPath.moveTo(center.dx, h * 0.15);
    shieldPath.lineTo(w * 0.25, h * 0.3);
    shieldPath.lineTo(w * 0.25, h * 0.65);
    shieldPath.quadraticBezierTo(center.dx, h * 0.85, w * 0.75, h * 0.65);
    shieldPath.lineTo(w * 0.75, h * 0.3);
    shieldPath.close();
    
    canvas.drawPath(shieldPath, shieldPaint);

    // Inner shield with gradient effect
    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
      ).createShader(Rect.fromLTWH(w * 0.3, h * 0.25, w * 0.4, h * 0.5));
    
    final innerPath = Path();
    innerPath.moveTo(center.dx, h * 0.25);
    innerPath.lineTo(w * 0.35, h * 0.35);
    innerPath.lineTo(w * 0.35, h * 0.6);
    innerPath.quadraticBezierTo(center.dx, h * 0.75, w * 0.65, h * 0.6);
    innerPath.lineTo(w * 0.65, h * 0.35);
    innerPath.close();
    
    canvas.drawPath(innerPath, innerPaint);

    // "Z" letter in the center
    final textPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final zPath = Path();
    // Top horizontal line
    zPath.moveTo(w * 0.42, h * 0.4);
    zPath.lineTo(w * 0.58, h * 0.4);
    zPath.lineTo(w * 0.58, h * 0.45);
    // Diagonal line
    zPath.lineTo(w * 0.47, h * 0.55);
    zPath.lineTo(w * 0.58, h * 0.55);
    zPath.lineTo(w * 0.58, h * 0.6);
    // Bottom horizontal line
    zPath.lineTo(w * 0.42, h * 0.6);
    zPath.lineTo(w * 0.42, h * 0.55);
    zPath.lineTo(w * 0.53, h * 0.45);
    zPath.lineTo(w * 0.42, h * 0.45);
    zPath.close();
    
    canvas.drawPath(zPath, textPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}