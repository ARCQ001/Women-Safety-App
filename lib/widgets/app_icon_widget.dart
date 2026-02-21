import 'package:flutter/material.dart';

class AppIconWidget extends StatelessWidget {
  final double size;
  
  const AppIconWidget({super.key, this.size = 512});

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
      ),
      child: CustomPaint(
        painter: AppIconPainter(),
        size: Size(size, size),
      ),
    );
  }
}

class AppIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Main shield shape
    final shieldPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final shieldPath = Path();
    shieldPath.moveTo(center.dx, h * 0.1);
    shieldPath.lineTo(w * 0.2, h * 0.25);
    shieldPath.lineTo(w * 0.2, h * 0.7);
    shieldPath.quadraticBezierTo(center.dx, h * 0.9, w * 0.8, h * 0.7);
    shieldPath.lineTo(w * 0.8, h * 0.25);
    shieldPath.close();
    
    canvas.drawPath(shieldPath, shieldPaint);

    // Inner shield with gradient
    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
      ).createShader(Rect.fromLTWH(w * 0.25, h * 0.2, w * 0.5, h * 0.6));
    
    final innerPath = Path();
    innerPath.moveTo(center.dx, h * 0.2);
    innerPath.lineTo(w * 0.3, h * 0.3);
    innerPath.lineTo(w * 0.3, h * 0.65);
    innerPath.quadraticBezierTo(center.dx, h * 0.8, w * 0.7, h * 0.65);
    innerPath.lineTo(w * 0.7, h * 0.3);
    innerPath.close();
    
    canvas.drawPath(innerPath, innerPaint);

    // Large "Z" letter
    final textPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final zPath = Path();
    // Top horizontal line
    zPath.moveTo(w * 0.38, h * 0.35);
    zPath.lineTo(w * 0.62, h * 0.35);
    zPath.lineTo(w * 0.62, h * 0.42);
    // Diagonal line
    zPath.lineTo(w * 0.45, h * 0.58);
    zPath.lineTo(w * 0.62, h * 0.58);
    zPath.lineTo(w * 0.62, h * 0.65);
    // Bottom horizontal line
    zPath.lineTo(w * 0.38, h * 0.65);
    zPath.lineTo(w * 0.38, h * 0.58);
    zPath.lineTo(w * 0.55, h * 0.42);
    zPath.lineTo(w * 0.38, h * 0.42);
    zPath.close();
    
    canvas.drawPath(zPath, textPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}