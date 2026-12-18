import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/pages/auth_page.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Onboarding welcome screen matching the reference design:
/// circular ECG pulse accents, doctor portrait with smooth bottom fade,
/// priority headline, and full-width "Get Started" pill CTA.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  static const Color _accentBlue = Color(0xFF2B6EF2);
  static const Color _glowBlue = Color(0xFFE7EFFD);
  static const Color _titleDark = Color(0xFF14181F);
  static const Color _subtitleGrey = Color(0xFF6B7280);

  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _bottomSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _bottomSlide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      FluidPageRoute<void>(builder: (BuildContext context) => const AuthPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Stack(
          children: <Widget>[
            // Crisp off-white studio backdrop transitioning to pure white at bottom
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: <double>[0.0, 0.65, 1.0],
                    colors: <Color>[
                      Color(0xFFF6F9FD),
                      Color(0xFFFCFDFF),
                      Colors.white,
                    ],
                  ),
                ),
              ),
            ),

            // Top-right circular ECG glow & pulse wave
            Positioned(
              top: -28,
              right: -46,
              child: RepaintBoundary(
                child: SizedBox(
                  width: 264,
                  height: 264,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Container(
                        width: 264,
                        height: 264,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: <Color>[
                              _glowBlue.withValues(alpha: 0.95),
                              _glowBlue.withValues(alpha: 0.45),
                              _glowBlue.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 204,
                        height: 204,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _glowBlue.withValues(alpha: 0.65),
                        ),
                      ),
                      CustomPaint(
                        size: const Size(210, 120),
                        painter: _EcgPulsePainter(
                          color: _accentBlue.withValues(alpha: 0.88),
                          strokeWidth: 3.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Mid-left subtle circular ECG accent peeking from the edge
            Positioned(
              top: screenSize.height * 0.41,
              left: -34,
              child: RepaintBoundary(
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _glowBlue.withValues(alpha: 0.72),
                  ),
                  child: Center(
                    child: CustomPaint(
                      size: const Size(64, 34),
                      painter: _EcgPulsePainter(
                        color: _accentBlue.withValues(alpha: 0.45),
                        strokeWidth: 1.8,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Centered doctor portrait blended seamlessly into the white bottom
            Positioned(
              top: MediaQuery.paddingOf(context).top + 18,
              left: 0,
              right: 0,
              bottom: 192,
              child: RepaintBoundary(
                child: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: <double>[0.0, 0.72, 0.95, 1.0],
                      colors: <Color>[
                        Colors.white,
                        Colors.white,
                        Color(0x26FFFFFF),
                        Colors.transparent,
                      ],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    'assets/images/welcome_doctor.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),

            // Bottom white fade + typography + "Get Started" pill button
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SlideTransition(
                position: _bottomSlide,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    28,
                    20,
                    MediaQuery.paddingOf(context).bottom + 20,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: <double>[0.0, 0.25, 1.0],
                      colors: <Color>[
                        Color(0x00FFFFFF),
                        Color(0xF5FFFFFF),
                        Colors.white,
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Text(
                        'Your Health, Our Priority',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: _subtitleGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Book Doctors. Check\nReports. Stay Healthy.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 27,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: _titleDark,
                        ),
                      ),
                      const SizedBox(height: 22),
                      FluidTap(
                        onTap: _openLogin,
                        child: Container(
                          height: 60,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _accentBlue,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x332B6EF2),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.only(left: 24, right: 7),
                          child: Row(
                            children: <Widget>[
                              const Expanded(
                                child: Text(
                                  'Get Started',
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Container(
                                width: 46,
                                height: 46,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.north_east_rounded,
                                  size: 21,
                                  color: _accentBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EcgPulsePainter extends CustomPainter {
  const _EcgPulsePainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double midY = size.height * 0.54;
    final Path path = Path()
      ..moveTo(0, midY)
      ..lineTo(size.width * 0.28, midY)
      ..lineTo(size.width * 0.38, size.height * 0.14)
      ..lineTo(size.width * 0.49, size.height * 0.90)
      ..lineTo(size.width * 0.58, size.height * 0.42)
      ..lineTo(size.width * 0.65, midY)
      ..lineTo(size.width, midY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EcgPulsePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}
