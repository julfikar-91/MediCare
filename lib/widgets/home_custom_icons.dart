import 'package:material_ui/material_ui.dart';

/// White-bordered blue shield with white medical cross for the hero card.
class ShieldPlusBadge extends StatelessWidget {
  const ShieldPlusBadge({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.12),
      painter: _ShieldPlusPainter(),
    );
  }
}

class _ShieldPlusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path shield = Path()
      ..moveTo(w * 0.5, h * 0.04)
      ..lineTo(w * 0.92, h * 0.20)
      ..quadraticBezierTo(w * 0.92, h * 0.66, w * 0.5, h * 0.96)
      ..quadraticBezierTo(w * 0.08, h * 0.66, w * 0.08, h * 0.20)
      ..close();

    canvas.drawPath(shield, Paint()..color = const Color(0xFF1D74F5));
    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );

    final Paint cross = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.48),
          width: w * 0.42,
          height: h * 0.14,
        ),
        const Radius.circular(2),
      ),
      cross,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.48),
          width: w * 0.14,
          height: h * 0.40,
        ),
        const Radius.circular(2),
      ),
      cross,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom vector icon matching the 4 Quick Access circles in the reference.
class QuickAccessGlyph extends StatelessWidget {
  const QuickAccessGlyph({super.key, required this.id, this.size = 24});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _QuickAccessGlyphPainter(id),
    );
  }
}

class _QuickAccessGlyphPainter extends CustomPainter {
  const _QuickAccessGlyphPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    switch (id) {
      case 'General Physician':
        _paintDoctor(canvas, size);
      case 'Specialists':
        _paintMedicalBag(canvas, size);
      case 'Lab Tests':
        _paintMicroscope(canvas, size);
      case 'Pharmacy':
        _paintPills(canvas, size);
    }
  }

  void _paintDoctor(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint blue = Paint()..color = const Color(0xFF0284C7);

    // Head
    canvas.drawCircle(Offset(w * 0.5, h * 0.28), w * 0.19, blue);

    // Shoulders
    final Path shoulders = Path()
      ..moveTo(w * 0.16, h * 0.88)
      ..quadraticBezierTo(w * 0.16, h * 0.56, w * 0.5, h * 0.56)
      ..quadraticBezierTo(w * 0.84, h * 0.56, w * 0.84, h * 0.88)
      ..close();
    canvas.drawPath(shoulders, blue);

    // White stethoscope V-loop on chest
    final Paint steth = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    final Path loop = Path()
      ..moveTo(w * 0.34, h * 0.60)
      ..quadraticBezierTo(w * 0.5, h * 0.82, w * 0.66, h * 0.60);
    canvas.drawPath(loop, steth);
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.78),
      2.1,
      Paint()..color = Colors.white,
    );
  }

  void _paintMedicalBag(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    const Color green = Color(0xFF16A36A);

    // Handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.33, h * 0.12, w * 0.34, h * 0.18),
        const Radius.circular(3),
      ),
      Paint()
        ..color = green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Bag body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.26, w * 0.80, h * 0.62),
        const Radius.circular(5),
      ),
      Paint()..color = green,
    );

    // White cross
    final Paint white = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.57),
          width: w * 0.36,
          height: h * 0.13,
        ),
        const Radius.circular(1.5),
      ),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.57),
          width: w * 0.13,
          height: h * 0.36,
        ),
        const Radius.circular(1.5),
      ),
      white,
    );
  }

  void _paintMicroscope(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = const Color(0xFF7C3AED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Base
    canvas.drawLine(
      Offset(w * 0.18, h * 0.88),
      Offset(w * 0.82, h * 0.88),
      stroke,
    );
    // Stage
    canvas.drawLine(
      Offset(w * 0.26, h * 0.68),
      Offset(w * 0.56, h * 0.68),
      stroke,
    );
    // Curved C-arm
    final Path arm = Path()
      ..moveTo(w * 0.58, h * 0.28)
      ..cubicTo(w * 0.82, h * 0.32, w * 0.82, h * 0.84, w * 0.56, h * 0.88);
    canvas.drawPath(arm, stroke);
    // Angled eyepiece tube
    canvas.drawLine(
      Offset(w * 0.54, h * 0.12),
      Offset(w * 0.36, h * 0.50),
      stroke,
    );
  }

  void _paintPills(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    const Color orange = Color(0xFFEA580C);

    // Angled capsule outline
    canvas.save();
    canvas.translate(w * 0.40, h * 0.48);
    canvas.rotate(-0.65);
    final RRect pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.68, height: h * 0.30),
      Radius.circular(h * 0.15),
    );
    canvas.drawRRect(
      pill,
      Paint()
        ..color = orange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Half-filled capsule
    canvas.clipRRect(pill);
    canvas.drawRect(
      Rect.fromLTWH(0, -h * 0.2, w * 0.4, h * 0.4),
      Paint()..color = orange,
    );
    canvas.restore();

    // Small round tablet on bottom-right
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.70),
      w * 0.16,
      Paint()..color = orange,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Stethoscope peeking into top-right of Full Body Checkup card.
class StethoscopeCornerArt extends StatelessWidget {
  const StethoscopeCornerArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(64, 54),
      painter: _StethoscopePainter(),
    );
  }
}

class _StethoscopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint blueTube = Paint()
      ..color = const Color(0xFF0866E8).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final Path loop = Path()
      ..moveTo(w * 0.20, h * 0.08)
      ..cubicTo(w * 0.12, h * 0.62, w * 0.72, h * 0.74, w * 0.84, h * 0.22);
    canvas.drawPath(loop, blueTube);

    final Path stem = Path()
      ..moveTo(w * 0.48, h * 0.56)
      ..quadraticBezierTo(w * 0.62, h * 0.90, w * 0.84, h * 0.76);
    canvas.drawPath(
      stem,
      Paint()
        ..color = const Color(0xFF1E293B).withValues(alpha: 0.68)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      Offset(w * 0.86, h * 0.74),
      5.5,
      Paint()..color = const Color(0xFF334155).withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Soft translucent outline heart peeking on top-right of Symptom Guidance card.
class OutlineHeartCornerArt extends StatelessWidget {
  const OutlineHeartCornerArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(62, 56),
      painter: _OutlineHeartPainter(),
    );
  }
}

class _OutlineHeartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path heart = Path()
      ..moveTo(w * 0.5, h * 0.86)
      ..cubicTo(w * 0.10, h * 0.60, w * 0.04, h * 0.20, w * 0.28, h * 0.14)
      ..cubicTo(w * 0.42, h * 0.10, w * 0.5, h * 0.26, w * 0.5, h * 0.30)
      ..cubicTo(w * 0.5, h * 0.26, w * 0.58, h * 0.10, w * 0.72, h * 0.14)
      ..cubicTo(w * 0.96, h * 0.20, w * 0.90, h * 0.60, w * 0.5, h * 0.86);

    canvas.drawPath(
      heart,
      Paint()
        ..color = const Color(0xFF8B5CF6).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
