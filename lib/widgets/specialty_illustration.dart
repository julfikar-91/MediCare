import 'package:material_ui/material_ui.dart';

/// Custom multi-color vector illustrations for every specialty card,
/// matching the reference Consult Doctor design.
class SpecialtyIllustration extends StatelessWidget {
  const SpecialtyIllustration({
    super.key,
    required this.specialty,
    this.size = 44,
  });

  final String specialty;
  final double size;

  Color _circleBg() {
    switch (specialty) {
      case 'All':
        return const Color(0xFFF1F5F9);
      case 'General Physician':
        return const Color(0xFFDBEAFE);
      case 'Cardiologist':
        return const Color(0xFFFEE2E2);
      case 'Dermatologist':
        return const Color(0xFFFEF3C7);
      case 'Pediatrician':
        return const Color(0xFFE0F2FE);
      case 'Neurologist':
        return const Color(0xFFEDE9FE);
      case 'Orthopedic':
        return const Color(0xFFCCFBF1);
      case 'Dentist':
        return const Color(0xFFE0F2FE);
      case 'Gynecologist':
        return const Color(0xFFFCE7F3);
      case 'ENT Specialist':
        return const Color(0xFFFFEDD5);
      case 'Ophthalmologist':
        return const Color(0xFFE0F2FE);
      default:
        return const Color(0xFFEFF6FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: _circleBg(), shape: BoxShape.circle),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.56, size * 0.56),
          painter: _SpecialtyPainter(specialty),
        ),
      ),
    );
  }
}

class _SpecialtyPainter extends CustomPainter {
  const _SpecialtyPainter(this.specialty);

  final String specialty;

  @override
  void paint(Canvas canvas, Size size) {
    switch (specialty) {
      case 'All':
        _paintAllGrid(canvas, size);
      case 'General Physician':
        _paintMedicalKit(canvas, size);
      case 'Cardiologist':
        _paintHeartEcg(canvas, size);
      case 'Dermatologist':
        _paintSkinLayer(canvas, size);
      case 'Pediatrician':
        _paintPediatrician(canvas, size);
      case 'Neurologist':
        _paintBrain(canvas, size);
      case 'Orthopedic':
        _paintBone(canvas, size);
      case 'Dentist':
        _paintTooth(canvas, size);
      case 'Gynecologist':
        _paintCareRibbon(canvas, size);
      case 'ENT Specialist':
        _paintEar(canvas, size);
      case 'Ophthalmologist':
        _paintEye(canvas, size);
      default:
        _paintMedicalKit(canvas, size);
    }
  }

  void _paintAllGrid(Canvas canvas, Size size) {
    final double cell = size.width * 0.42;
    final double gap = size.width * 0.16;
    final Radius r = Radius.circular(size.width * 0.12);

    final List<({Offset pos, Color color})> boxes =
        <({Offset pos, Color color})>[
          (pos: Offset.zero, color: const Color(0xFF3B82F6)),
          (pos: Offset(cell + gap, 0), color: const Color(0xFFEF4444)),
          (pos: Offset(0, cell + gap), color: const Color(0xFFF59E0B)),
          (pos: Offset(cell + gap, cell + gap), color: const Color(0xFF10B981)),
        ];

    for (final b in boxes) {
      final Paint stroke = Paint()
        ..color = b.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      final Paint fill = Paint()
        ..color = b.color.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill;
      final RRect rr = RRect.fromRectAndRadius(
        Rect.fromLTWH(b.pos.dx, b.pos.dy, cell, cell),
        r,
      );
      canvas.drawRRect(rr, fill);
      canvas.drawRRect(rr, stroke);
    }
  }

  void _paintMedicalKit(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Handle
    final Paint outline = Paint()
      ..color = const Color(0xFF1E3A8A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final RRect handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.10, w * 0.40, h * 0.20),
      const Radius.circular(3),
    );
    canvas.drawRRect(handle, outline);

    // Kit body
    final RRect body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.25, w * 0.84, h * 0.64),
      const Radius.circular(5),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF60A5FA));
    canvas.drawRRect(body, outline);

    // White cross
    final Paint crossPaint = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.57),
          width: w * 0.36,
          height: h * 0.13,
        ),
        const Radius.circular(2),
      ),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.57),
          width: w * 0.13,
          height: h * 0.36,
        ),
        const Radius.circular(2),
      ),
      crossPaint,
    );
  }

  void _paintHeartEcg(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path heart = Path()
      ..moveTo(w * 0.5, h * 0.86)
      ..cubicTo(w * 0.10, h * 0.62, w * 0.04, h * 0.22, w * 0.28, h * 0.16)
      ..cubicTo(w * 0.42, h * 0.12, w * 0.5, h * 0.26, w * 0.5, h * 0.30)
      ..cubicTo(w * 0.5, h * 0.26, w * 0.58, h * 0.12, w * 0.72, h * 0.16)
      ..cubicTo(w * 0.96, h * 0.22, w * 0.90, h * 0.62, w * 0.5, h * 0.86);

    canvas.drawPath(heart, Paint()..color = const Color(0xFFFCA5A5));
    canvas.drawPath(
      heart,
      Paint()
        ..color = const Color(0xFFB91C1C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7,
    );

    final Path ecg = Path()
      ..moveTo(w * 0.14, h * 0.50)
      ..lineTo(w * 0.34, h * 0.50)
      ..lineTo(w * 0.43, h * 0.30)
      ..lineTo(w * 0.54, h * 0.68)
      ..lineTo(w * 0.63, h * 0.45)
      ..lineTo(w * 0.86, h * 0.50);

    canvas.drawPath(
      ecg,
      Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintSkinLayer(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Lower dermis block
    final RRect dermis = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.56, w * 0.84, h * 0.32),
      const Radius.circular(4),
    );
    canvas.drawRRect(dermis, Paint()..color = const Color(0xFFFDA4AF));

    // Upper epidermis layer
    final RRect epidermis = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.40, w * 0.84, h * 0.20),
      const Radius.circular(4),
    );
    canvas.drawRRect(epidermis, Paint()..color = const Color(0xFFFDE68A));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.40, w * 0.84, h * 0.48),
        const Radius.circular(4),
      ),
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Hair follicle line
    final Path hair = Path()
      ..moveTo(w * 0.48, h * 0.84)
      ..quadraticBezierTo(w * 0.48, h * 0.34, w * 0.62, h * 0.14);
    canvas.drawPath(
      hair,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Subtle pore dots
    final Paint dot = Paint()..color = const Color(0xFF92400E);
    canvas.drawCircle(Offset(w * 0.25, h * 0.30), 1.4, dot);
    canvas.drawCircle(Offset(w * 0.76, h * 0.30), 1.4, dot);
  }

  void _paintPediatrician(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint outline = Paint()
      ..color = const Color(0xFF1E3A8A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7;

    // Baby swaddle
    final RRect swaddle = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.48, w * 0.56, h * 0.42),
      const Radius.circular(10),
    );
    canvas.drawRRect(swaddle, Paint()..color = const Color(0xFF93C5FD));
    canvas.drawRRect(swaddle, outline);

    // Baby head
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.32),
      w * 0.22,
      Paint()..color = const Color(0xFFFDE68A),
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.32), w * 0.22, outline);

    // Smile & eyes
    final Paint face = Paint()..color = const Color(0xFF1E3A8A);
    canvas.drawCircle(Offset(w * 0.43, h * 0.30), 1.5, face);
    canvas.drawCircle(Offset(w * 0.57, h * 0.30), 1.5, face);
  }

  void _paintBrain(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint fill = Paint()..color = const Color(0xFFC4B5FD);
    final Paint stroke = Paint()
      ..color = const Color(0xFF5B21B6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7;

    canvas.drawOval(
      Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.36, h * 0.64),
      fill,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.50, h * 0.18, w * 0.36, h * 0.64),
      fill,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.36, h * 0.64),
      stroke,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.50, h * 0.18, w * 0.36, h * 0.64),
      stroke,
    );
  }

  void _paintBone(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint fill = Paint()..color = const Color(0xFF99F6E4);
    final Paint stroke = Paint()
      ..color = const Color(0xFF0F766E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7;

    final RRect shaft = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.5),
        width: w * 0.28,
        height: h * 0.66,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(shaft, fill);
    canvas.drawRRect(shaft, stroke);
  }

  void _paintTooth(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path tooth = Path()
      ..moveTo(w * 0.22, h * 0.24)
      ..quadraticBezierTo(w * 0.50, h * 0.12, w * 0.78, h * 0.24)
      ..quadraticBezierTo(w * 0.84, h * 0.58, w * 0.68, h * 0.86)
      ..lineTo(w * 0.56, h * 0.62)
      ..lineTo(w * 0.44, h * 0.62)
      ..lineTo(w * 0.32, h * 0.86)
      ..quadraticBezierTo(w * 0.16, h * 0.58, w * 0.22, h * 0.24);
    canvas.drawPath(tooth, Paint()..color = Colors.white);
    canvas.drawPath(
      tooth,
      Paint()
        ..color = const Color(0xFF0284C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  void _paintCareRibbon(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.32),
      w * 0.16,
      Paint()..color = const Color(0xFFF472B6),
    );
    final Path body = Path()
      ..moveTo(w * 0.26, h * 0.84)
      ..quadraticBezierTo(w * 0.50, h * 0.44, w * 0.74, h * 0.84)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFDB2777));
  }

  void _paintEar(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path ear = Path()
      ..moveTo(w * 0.34, h * 0.32)
      ..cubicTo(w * 0.34, h * 0.12, w * 0.74, h * 0.14, w * 0.72, h * 0.42)
      ..cubicTo(w * 0.70, h * 0.64, w * 0.46, h * 0.72, w * 0.44, h * 0.86);
    canvas.drawPath(
      ear,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintEye(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path eye = Path()
      ..moveTo(w * 0.10, h * 0.50)
      ..quadraticBezierTo(w * 0.50, h * 0.18, w * 0.90, h * 0.50)
      ..quadraticBezierTo(w * 0.50, h * 0.82, w * 0.10, h * 0.50);
    canvas.drawPath(eye, Paint()..color = Colors.white);
    canvas.drawPath(
      eye,
      Paint()
        ..color = const Color(0xFF0284C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.14,
      Paint()..color = const Color(0xFF0284C7),
    );
  }

  @override
  bool shouldRepaint(covariant _SpecialtyPainter oldDelegate) {
    return oldDelegate.specialty != specialty;
  }
}
