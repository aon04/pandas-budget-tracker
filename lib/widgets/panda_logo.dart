import 'package:flutter/material.dart';

class PandaLogo extends StatelessWidget {
  const PandaLogo({super.key, this.size = 96, this.showWordmark = true});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(size),
          painter: _PandaPainter(),
        ),
        if (showWordmark) ...[
          const SizedBox(height: 10),
          const Text(
            'PANDA',
            style: TextStyle(
              letterSpacing: 6,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ],
    );
  }
}

class _PandaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final white = Paint()..color = Colors.white;
    final black = Paint()..color = Colors.black;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03;

    canvas.drawCircle(Offset(size.width * 0.28, size.height * 0.24), size.width * 0.12, white);
    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.24), size.width * 0.12, white);
    canvas.drawCircle(center, size.width * 0.34, white);
    canvas.drawCircle(center, size.width * 0.34, stroke);

    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.37, size.height * 0.45), width: size.width * 0.18, height: size.height * 0.24),
      black,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.63, size.height * 0.45), width: size.width * 0.18, height: size.height * 0.24),
      black,
    );

    canvas.drawCircle(Offset(size.width * 0.38, size.height * 0.44), size.width * 0.035, white);
    canvas.drawCircle(Offset(size.width * 0.62, size.height * 0.44), size.width * 0.035, white);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.50, size.height * 0.61), width: size.width * 0.18, height: size.height * 0.12),
      black,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.44, size.height * 0.69)
        ..quadraticBezierTo(size.width * 0.50, size.height * 0.75, size.width * 0.56, size.height * 0.69),
      stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
