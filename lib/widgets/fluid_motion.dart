import 'dart:ui';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/theme/app_colors.dart';

/// App-wide scroll behavior providing smooth rubber-band boundary resistance.
class FluidScrollBehavior extends MaterialScrollBehavior {
  const FluidScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

/// Instant pointer-down tactile scale + subtle haptic feedback wrapper.
/// Responds on pointer-down (0ms latency) and springs back cleanly on release.
class FluidTap extends StatefulWidget {
  const FluidTap({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.965,
    this.enableHaptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enableHaptic;

  @override
  State<FluidTap> createState() => _FluidTapState();
}

class _FluidTapState extends State<FluidTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const SpringDescription _releaseSpring = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 32.0,
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap == null) {
      return;
    }
    if (widget.enableHaptic) {
      HapticFeedback.selectionClick();
    }
    _controller.animateTo(
      widget.pressedScale,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOutCubic,
    );
  }

  void _springBack() {
    final SpringSimulation simulation = SpringSimulation(
      _releaseSpring,
      _controller.value,
      1.0,
      0.0,
    );
    _controller.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: (_) {
        _springBack();
        widget.onTap?.call();
      },
      onTapCancel: _springBack,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          return Transform.scale(scale: _controller.value, child: child);
        },
        child: widget.child,
      ),
    );
  }
}

/// Translucent frosted-glass surface for floating bottom navigation and action bars.
class FrostedGlassSurface extends StatelessWidget {
  const FrostedGlassSurface({
    super.key,
    required this.child,
    this.blurSigma = 18.0,
    this.opacity = 0.84,
    this.borderTop = true,
  });

  final Widget child;
  final double blurSigma;
  final double opacity;
  final bool borderTop;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withValues(alpha: opacity),
            border: borderTop
                ? const Border(
                    top: BorderSide(color: AppColors.border, width: 0.8),
                  )
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Smooth, interruptible-feeling fluid page route with subtle parallax slide + fade.
class FluidPageRoute<T> extends PageRouteBuilder<T> {
  FluidPageRoute({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) {
              return builder(context);
            },
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              final bool reduceMotion =
                  MediaQuery.maybeOf(context)?.disableAnimations ?? false;
              if (reduceMotion) {
                return FadeTransition(opacity: animation, child: child);
              }
              final CurvedAnimation curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
                reverseCurve: Curves.easeInCubic,
              );
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.08, 0),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
      );
}
