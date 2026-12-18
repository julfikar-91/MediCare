import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/pages/home_page.dart';
import 'package:dr_pro/pages/welcome_page.dart';
import 'package:dr_pro/services/auth_session_service.dart';
import 'package:dr_pro/theme/app_colors.dart';

/// Instant, zero-latency animated healthcare splash screen with no loading bars.
/// Routes persisted logged-in users directly to [HomePage] and others to [WelcomePage].
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.displayDuration = const Duration(milliseconds: 1450),
  });

  final Duration displayDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _ringScale;
  late final Animation<double> _ringOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Future<void> _sessionFuture;
  Timer? _navigationTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _sessionFuture = AuthSessionService.instance.loadSession();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _logoScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _ringScale = Tween<double>(begin: 0.80, end: 1.32).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.05, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _ringOpacity = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: 0.24),
        weight: 35,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.24, end: 0.06),
        weight: 65,
      ),
    ]).animate(_controller);

    _textOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.78, curve: Curves.easeOutCubic),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.22, 0.78, curve: Curves.easeOutCubic),
          ),
        );

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      precacheImage(
        const AssetImage('assets/images/drpro_logo.png'),
        context,
      ).catchError((_) {});
      precacheImage(
        const AssetImage('assets/images/welcome_doctor.png'),
        context,
      ).catchError((_) {});
      precacheImage(
        const AssetImage('assets/images/login_nurse.png'),
        context,
      ).catchError((_) {});
    });

    _navigationTimer = Timer(widget.displayDuration, _navigateNext);
  }

  Future<void> _navigateNext() async {
    await _sessionFuture;
    if (!mounted || _navigated) {
      return;
    }
    _navigated = true;

    final bool isLoggedIn = AuthSessionService.instance.isLoggedIn;
    final String userName =
        AuthSessionService.instance.savedProfile?.name ?? 'Julfikar';

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) {
              return isLoggedIn
                  ? HomePage(userName: userName)
                  : const WelcomePage();
            },
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
                child: child,
              );
            },
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.14),
                  radius: 1.05,
                  colors: <Color>[
                    Color(0xFFFFFFFF),
                    Color(0xFFF4F7FC),
                    Color(0xFFEAF1FE),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (BuildContext context, Widget? child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          Transform.scale(
                            scale: _ringScale.value,
                            child: Container(
                              width: 132,
                              height: 132,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primaryEmerald.withValues(
                                  alpha: _ringOpacity.value,
                                ),
                              ),
                            ),
                          ),
                          ScaleTransition(scale: _logoScale, child: child),
                        ],
                      );
                    },
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: AppColors.border),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x1F0866E8),
                            blurRadius: 28,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/images/drpro_logo.png',
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  FadeTransition(
                    opacity: _textOpacity,
                    child: SlideTransition(
                      position: _textSlide,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: <Widget>[
                            Text(
                              'NIRMANAKAYA HEALTCARE',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: AppColors.darkText,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Smart Healthcare & Clinical Companion',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.secondaryText,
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
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: SafeArea(
              top: false,
              child: FadeTransition(
                opacity: _textOpacity,
                child: const Text(
                  'Trusted Care • Anytime',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
