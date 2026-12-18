import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';
import 'package:dr_pro/widgets/home_custom_icons.dart';

/// Auto-sliding hero banner carousel matching the reference screenshot on slide 0
/// ("Consult a Doctor Online") with proportional left/right responsive layout.
class ConsultOnlineHeroCard extends StatefulWidget {
  const ConsultOnlineHeroCard({
    super.key,
    required this.onBookNow,
    this.onLabTestPressed,
    this.onAskAiPressed,
    this.autoSlideInterval = const Duration(seconds: 4),
  });

  final VoidCallback onBookNow;
  final VoidCallback? onLabTestPressed;
  final VoidCallback? onAskAiPressed;
  final Duration autoSlideInterval;

  @override
  State<ConsultOnlineHeroCard> createState() => _ConsultOnlineHeroCardState();
}

class _ConsultOnlineHeroCardState extends State<ConsultOnlineHeroCard> {
  static const int _posterCount = 3;

  late final PageController _pageController;
  Timer? _autoSlideTimer;
  int _currentIndex = 0;
  bool _isUserDragging = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();
  }

  @override
  void didUpdateWidget(covariant ConsultOnlineHeroCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoSlideInterval != widget.autoSlideInterval) {
      _startAutoSlide();
    }
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    if (widget.autoSlideInterval <= Duration.zero) {
      return;
    }
    _autoSlideTimer = Timer.periodic(widget.autoSlideInterval, (_) {
      if (!mounted || _isUserDragging || !_pageController.hasClients) {
        return;
      }
      final int nextIndex = (_currentIndex + 1) % _posterCount;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _goToSlide(int index) {
    if (!_pageController.hasClients || index == _currentIndex) {
      return;
    }
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 224,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0D0866E8),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double cardWidth = constraints.maxWidth;
          final double horizontalPad = (cardWidth * 0.044).clamp(12.0, 18.0);
          final double rightVisualWidth = (cardWidth * 0.43).clamp(
            126.0,
            180.0,
          );
          final double portraitTextRightInset = (rightVisualWidth * 0.88).clamp(
            112.0,
            160.0,
          );
          final double previewCardWidth = (cardWidth * 0.37).clamp(
            116.0,
            158.0,
          );
          final double cardTextRightInset = previewCardWidth + 20;
          final bool isCompact = cardWidth < 340;

          return Stack(
            children: <Widget>[
              NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification notification) {
                  if (notification is ScrollStartNotification &&
                      notification.dragDetails != null) {
                    _isUserDragging = true;
                  } else if (notification is ScrollEndNotification) {
                    if (_isUserDragging) {
                      _isUserDragging = false;
                      _startAutoSlide();
                    }
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _posterCount,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (int index) {
                    if (mounted && _currentIndex != index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    }
                  },
                  itemBuilder: (BuildContext context, int index) {
                    return switch (index) {
                      0 => _HeroPosterSlideFrame(
                        gradientColors: const <Color>[
                          Color(0xFFFFFFFF),
                          Color(0xFFEAF2FE),
                          Color(0xFFD5E6FD),
                        ],
                        horizontalPad: horizontalPad,
                        textRightInset: portraitTextRightInset,
                        badgeDotColor: AppColors.successGreen,
                        badgeLabel: '24/7 CARE',
                        headlineFontSize: isCompact ? 18.5 : 19.5,
                        titleSpans: const <InlineSpan>[
                          TextSpan(text: 'Consult a\n'),
                          TextSpan(
                            text: 'Doctor',
                            style: TextStyle(color: AppColors.primaryEmerald),
                          ),
                          TextSpan(text: ' Online'),
                        ],
                        subtitle: 'Verified specialists available\nfor video & clinic visits.',
                        ctaLabel: 'Book Now',
                        ctaColor: AppColors.primaryEmerald,
                        onCtaTap: widget.onBookNow,
                        backgroundDecorations: <Widget>[
                          Positioned(
                            right: -rightVisualWidth * 0.12,
                            top: 10,
                            child: Container(
                              width: rightVisualWidth * 1.08,
                              height: rightVisualWidth * 1.08,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF93C5FD)
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                          ),
                          Positioned(
                            right: rightVisualWidth + 6,
                            top: 18,
                            child: Icon(
                              Icons.add_rounded,
                              size: 30,
                              color: AppColors.primaryEmerald.withValues(
                                alpha: 0.12,
                              ),
                            ),
                          ),
                        ],
                        rightVisual: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            Positioned(
                              right: -4,
                              top: 8,
                              bottom: 0,
                              width: rightVisualWidth,
                              child: Image.asset(
                                'assets/images/home_hero_doctor.png',
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                gaplessPlayback: true,
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                            Positioned(
                              right: 12,
                              top: 18,
                              child: ShieldPlusBadge(
                                size: (rightVisualWidth * 0.22).clamp(
                                  30.0,
                                  36.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      1 => _HeroPosterSlideFrame(
                        gradientColors: const <Color>[
                          Color(0xFFFFFFFF),
                          Color(0xFFECFDF5),
                          Color(0xFFD1FAE5),
                        ],
                        horizontalPad: horizontalPad,
                        textRightInset: cardTextRightInset,
                        badgeDotColor: const Color(0xFF059669),
                        badgeLabel: 'HOME PICKUP',
                        headlineFontSize: isCompact ? 18.5 : 19.5,
                        titleSpans: const <InlineSpan>[
                          TextSpan(text: 'Book '),
                          TextSpan(
                            text: 'Lab Tests',
                            style: TextStyle(color: Color(0xFF047857)),
                          ),
                          TextSpan(text: '\nAt Home'),
                        ],
                        subtitle: 'NABL certified labs with fast\ndigital reports in 24 hrs.',
                        ctaLabel: 'Book Test',
                        ctaColor: AppColors.primaryEmerald,
                        onCtaTap: widget.onLabTestPressed ?? widget.onBookNow,
                        backgroundDecorations: <Widget>[
                          Positioned(
                            right: -rightVisualWidth * 0.10,
                            top: 12,
                            child: Container(
                              width: rightVisualWidth * 1.04,
                              height: rightVisualWidth * 1.04,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF34D399)
                                    .withValues(alpha: 0.22),
                              ),
                            ),
                          ),
                          Positioned(
                            right: rightVisualWidth + 8,
                            top: 18,
                            child: Icon(
                              Icons.science_rounded,
                              size: 26,
                              color: const Color(0xFF059669)
                                  .withValues(alpha: 0.14),
                            ),
                          ),
                        ],
                        rightVisual: Positioned(
                          right: 12,
                          top: 20,
                          bottom: 28,
                          width: previewCardWidth,
                          child: _HeroLabPreviewCard(),
                        ),
                      ),
                      _ => _HeroPosterSlideFrame(
                        gradientColors: const <Color>[
                          Color(0xFFFFFFFF),
                          Color(0xFFEEF2FF),
                          Color(0xFFDBE8FE),
                        ],
                        horizontalPad: horizontalPad,
                        textRightInset: cardTextRightInset,
                        badgeDotColor: AppColors.primaryEmerald,
                        badgeLabel: 'SMART AI CARE',
                        headlineFontSize: isCompact ? 18.5 : 19.5,
                        titleSpans: const <InlineSpan>[
                          TextSpan(text: 'Ask '),
                          TextSpan(
                            text: 'Nirmanakaya AI',
                            style: TextStyle(color: AppColors.primaryEmerald),
                          ),
                          TextSpan(text: '\nIn Seconds'),
                        ],
                        subtitle: 'Check symptoms, medicines &\nget quick doctor guidance.',
                        ctaLabel: 'Ask AI Now',
                        ctaColor: AppColors.primaryEmerald,
                        onCtaTap: widget.onAskAiPressed ?? widget.onBookNow,
                        backgroundDecorations: <Widget>[
                          Positioned(
                            right: -rightVisualWidth * 0.10,
                            top: 10,
                            child: Container(
                              width: rightVisualWidth * 1.06,
                              height: rightVisualWidth * 1.06,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF818CF8)
                                    .withValues(alpha: 0.22),
                              ),
                            ),
                          ),
                          Positioned(
                            right: rightVisualWidth + 8,
                            top: 18,
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              size: 24,
                              color: AppColors.primaryEmerald.withValues(
                                alpha: 0.16,
                              ),
                            ),
                          ),
                        ],
                        rightVisual: Positioned(
                          right: 12,
                          top: 20,
                          bottom: 28,
                          width: previewCardWidth,
                          child: _HeroAiPreviewCard(),
                        ),
                      ),
                    };
                  },
                ),
              ),
              // Interactive bottom-center dot indicators synced with current poster
              Positioned(
                left: 0,
                right: 0,
                bottom: 9,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(_posterCount, (int index) {
                    final bool isActive = index == _currentIndex;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _goToSlide(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 4,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          width: isActive ? 16 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.primaryEmerald
                                : AppColors.secondaryText.withValues(
                                    alpha: 0.30,
                                  ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroPosterSlideFrame extends StatelessWidget {
  const _HeroPosterSlideFrame({
    required this.gradientColors,
    required this.horizontalPad,
    required this.textRightInset,
    required this.badgeDotColor,
    required this.badgeLabel,
    required this.headlineFontSize,
    required this.titleSpans,
    required this.subtitle,
    required this.ctaLabel,
    required this.ctaColor,
    required this.onCtaTap,
    required this.backgroundDecorations,
    required this.rightVisual,
  });

  final List<Color> gradientColors;
  final double horizontalPad;
  final double textRightInset;
  final Color badgeDotColor;
  final String badgeLabel;
  final double headlineFontSize;
  final List<InlineSpan> titleSpans;
  final String subtitle;
  final String ctaLabel;
  final Color ctaColor;
  final VoidCallback onCtaTap;
  final List<Widget> backgroundDecorations;
  final Widget rightVisual;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: const <double>[0.0, 0.55, 1.0],
          colors: gradientColors,
        ),
      ),
      child: Stack(
        children: <Widget>[
          ...backgroundDecorations,
          rightVisual,
          Padding(
            padding: EdgeInsets.fromLTRB(horizontalPad, 16, textRightInset, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x0A101B33),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.circle, size: 7, color: badgeDotColor),
                      const SizedBox(width: 5),
                      Text(
                        badgeLabel,
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.4,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                    ],
                  ),
                ),
                RichText(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: headlineFontSize,
                      height: 1.15,
                      letterSpacing: -0.4,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkText,
                    ),
                    children: titleSpans,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.6,
                    height: 1.32,
                    color: Color(0xFF475569),
                  ),
                ),
                FluidTap(
                  onTap: onCtaTap,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: ctaColor,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: ctaColor.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              ctaLabel,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroLabPreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA7F3D0)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12059669),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFFECFDF5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.biotech_rounded,
                  size: 17,
                  color: Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'NABL',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF047857),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Full Body Panel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'CBC • Thyroid • Sugar',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: <Widget>[
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'From ₹350',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF047857),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.verified_rounded,
                  size: 13,
                  color: Color(0xFF16A36A),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAiPreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x140866E8),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppColors.primaryEmerald,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Nirmanakaya AI',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    Text(
                      'Online',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Describe symptoms\nfor instant triage...',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                height: 1.28,
                color: AppColors.darkText,
              ),
            ),
          ),
          const Row(
            children: <Widget>[
              _AiMiniTag(label: 'Fever'),
              SizedBox(width: 5),
              _AiMiniTag(label: 'Help'),
            ],
          ),
        ],
      ),
    );
  }
}

class _AiMiniTag extends StatelessWidget {
  const _AiMiniTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryEmerald,
          ),
        ),
      ),
    );
  }
}

/// 4-tile Quick Access row with color-coded pastel icon circles and "See All".
class QuickAccessSection extends StatelessWidget {
  const QuickAccessSection({super.key, required this.onItemTap, this.onSeeAll});

  final ValueChanged<String> onItemTap;
  final VoidCallback? onSeeAll;

  static const List<
    ({String id, String label, IconData icon, Color bgColor, Color iconColor})
  >
  _tiles =
      <
        ({
          String id,
          String label,
          IconData icon,
          Color bgColor,
          Color iconColor,
        })
      >[
        (
          id: 'General Physician',
          label: 'General\nPhysician',
          icon: Icons.person_outline_rounded,
          bgColor: Color(0xFFE0F2FE),
          iconColor: Color(0xFF0284C7),
        ),
        (
          id: 'Specialists',
          label: 'Specialists',
          icon: Icons.medical_services_rounded,
          bgColor: Color(0xFFD1FAE5),
          iconColor: AppColors.successGreen,
        ),
        (
          id: 'Lab Tests',
          label: 'Lab Tests',
          icon: Icons.biotech_rounded,
          bgColor: Color(0xFFEDE9FE),
          iconColor: Color(0xFF7C3AED),
        ),
        (
          id: 'Pharmacy',
          label: 'Pharmacy',
          icon: Icons.medication_rounded,
          bgColor: Color(0xFFFFEDD5),
          iconColor: Color(0xFFEA580C),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(
              child: Text(
                'Quick Access',
                style: TextStyle(
                  fontSize: 17,
                  letterSpacing: -0.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onSeeAll ?? () => onItemTap('Specialists'),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'See All',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: AppColors.primaryEmerald,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: List<Widget>.generate(_tiles.length, (int index) {
            final tile = _tiles[index];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == _tiles.length - 1 ? 0 : 10,
                ),
                child: FluidTap(
                  onTap: () => onItemTap(tile.id),
                  pressedScale: 0.95,
                  child: Container(
                    height: 102,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x08101B33),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: tile.bgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: QuickAccessGlyph(id: tile.id, size: 22),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tile.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Upcoming Appointment card matching the reference layout and copy.
class UpcomingAppointmentSection extends StatelessWidget {
  const UpcomingAppointmentSection({
    super.key,
    required this.latestBooking,
    required this.onSeeAll,
    required this.onCardTap,
  });

  final AppointmentBooking? latestBooking;
  final VoidCallback onSeeAll;
  final VoidCallback onCardTap;

  String _formatDate(DateTime date) {
    const List<String> weekdays = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final String dayName = weekdays[(date.weekday - 1).clamp(0, 6)];
    final String monthName = months[(date.month - 1).clamp(0, 11)];
    return '$dayName, $monthName ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final AppointmentBooking? booking = latestBooking;
    final String doctorName = booking?.doctorName ?? 'Dr. Subhajit Sen';
    final String speciality = booking != null
        ? booking.consultationType
        : 'Cardiologist';
    final String schedule = booking != null
        ? '${_formatDate(booking.date)} • ${booking.timeSlot}'
        : 'Tue, Apr 29 • 10:30 AM';
    final String statusText = booking != null
        ? booking.status.split(' ').first
        : 'Confirmed';

    final List<String> parts = doctorName
        .replaceFirst(RegExp(r'^Dr\.?\s*', caseSensitive: false), '')
        .trim()
        .split(RegExp(r'\s+'));
    final String initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (parts.isNotEmpty && parts.first.isNotEmpty
              ? parts.first[0].toUpperCase()
              : 'DR');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(
              Icons.calendar_month_outlined,
              size: 19,
              color: AppColors.primaryEmerald,
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                'Upcoming Appointment',
                style: TextStyle(
                  fontSize: 16.5,
                  letterSpacing: -0.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onSeeAll,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'See All',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: AppColors.primaryEmerald,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FluidTap(
          onTap: onCardTap,
          pressedScale: 0.985,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x08101B33),
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFFEFF6FF),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        doctorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        speciality,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 12.5,
                            color: AppColors.secondaryText,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              schedule,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.8,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 13,
                        color: AppColors.successGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.successGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: AppColors.secondaryText,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
