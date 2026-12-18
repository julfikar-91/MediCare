import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/pages/ai_chat_page.dart';
import 'package:dr_pro/pages/booking_confirmation_page.dart';
import 'package:dr_pro/pages/bookings_page.dart';
import 'package:dr_pro/pages/consult_doctor_page.dart';
import 'package:dr_pro/pages/doctor_profile_page.dart';
import 'package:dr_pro/pages/lab_tests_page.dart';
import 'package:dr_pro/pages/profile_page.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/drpro_ai_card.dart';
import 'package:dr_pro/widgets/fitness_promo_card.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';
import 'package:dr_pro/widgets/health_journey_row.dart';
import 'package:dr_pro/widgets/home_custom_icons.dart';
import 'package:dr_pro/widgets/home_reference_sections.dart';

typedef VoiceListenHandler = Future<void> Function({
  required ValueChanged<String> onTranscript,
  required VoidCallback onCompleted,
  required VoidCallback onUnavailable,
});

/// Main Medical Clinic / Healthcare Home Screen matching the reference layout
/// with 5-tab bottom navigation (Home, Bookings, DrPro AI, Health, Profile).
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.userName = 'Julfikar',
    this.voiceListenOverride,
  });

  final String userName;
  final VoiceListenHandler? voiceListenOverride;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedNavIndex = 0;
  bool _isOpeningAi = false;

  @override
  void initState() {
    super.initState();
    DoctorStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    DoctorStore.instance.removeListener(_onStoreChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openConsultDoctor({String? initialSpeciality}) {
    Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) => ConsultDoctorPage(
          defaultPatientName: widget.userName,
          initialSpeciality: initialSpeciality,
        ),
      ),
    );
  }

  void _openLabTests() {
    Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) => const LabTestsPage(),
      ),
    );
  }

  Future<void> _openAiChat([String? initialPrompt]) async {
    if (_isOpeningAi) {
      return;
    }
    _isOpeningAi = true;
    await Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) =>
            AiChatPage(initialPrompt: initialPrompt),
      ),
    );
    _isOpeningAi = false;
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryEmerald,
        ),
      );
  }

  Widget _buildHomeBody() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _TopHeader(
              userName: widget.userName,
              onNotificationTap: () => _showFeedback('No new notifications'),
            ),
            const SizedBox(height: 16),
            _HospitalSearchBar(
              controller: _searchController,
              voiceListenOverride: widget.voiceListenOverride,
              onSubmitted: (String query) {
                final String trimmed = query.trim();
                if (trimmed.isNotEmpty) {
                  _openConsultDoctor();
                }
              },
              onVoiceUnavailable: () => _showFeedback(
                'Microphone permission is needed for voice search',
              ),
            ),
            const SizedBox(height: 16),
            ConsultOnlineHeroCard(
              onBookNow: () => _openConsultDoctor(),
              onLabTestPressed: _openLabTests,
              onAskAiPressed: () => _openAiChat(),
            ),
            const SizedBox(height: 20),
            QuickAccessSection(
              onSeeAll: () => _openConsultDoctor(),
              onItemTap: (String id) {
                if (id == 'General Physician') {
                  _openConsultDoctor(initialSpeciality: 'General Physician');
                  return;
                }
                if (id == 'Specialists') {
                  _openConsultDoctor();
                  return;
                }
                if (id == 'Lab Tests') {
                  _openLabTests();
                  return;
                }
                _showFeedback('Selected $id');
              },
            ),
            const SizedBox(height: 20),
            UpcomingAppointmentSection(
              latestBooking: DoctorStore.instance.latestUserBooking,
              onSeeAll: () => setState(() => _selectedNavIndex = 1),
              onCardTap: () {
                final AppointmentBooking? latest =
                    DoctorStore.instance.latestUserBooking;
                if (latest != null) {
                  Navigator.of(context).push(
                    FluidPageRoute<void>(
                      builder: (BuildContext context) =>
                          BookingConfirmationPage(booking: latest),
                    ),
                  );
                  return;
                }
                Navigator.of(context).push(
                  FluidPageRoute<void>(
                    builder: (BuildContext context) => DoctorProfilePage(
                      doctor: DoctorStore.demoDoctors[1],
                      defaultPatientName: widget.userName,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            _DiagnosticsAndCareStrip(
              onLabTap: _openLabTests,
              onAiTap: () => _openAiChat(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTab() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Health & Wellness',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Daily fitness goals, yoga routines, and preventive care.',
              style: TextStyle(fontSize: 13.5, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 18),
            FitnessPromoCard(
              onTap: () => _showFeedback('Daily fitness tracker active'),
            ),
            const SizedBox(height: 20),
            HealthJourneyRow(
              onServiceTap: (String service) {
                if (service == 'Consult Doctor') {
                  _openConsultDoctor();
                  return;
                }
                if (service == 'Lab Test') {
                  _openLabTests();
                  return;
                }
                _showFeedback('Selected $service');
              },
            ),
            const SizedBox(height: 20),
            DrProAiCard(onExplorePressed: _openAiChat),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int stackIndex = switch (_selectedNavIndex) {
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 0,
    };

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      extendBody: true,
      body: IndexedStack(
        index: stackIndex,
        children: <Widget>[
          _buildHomeBody(),
          const BookingsPage(),
          _buildHealthTab(),
          const ProfilePage(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.selectionClick();
          _openAiChat();
        },
        backgroundColor: AppColors.primaryEmerald,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      bottomNavigationBar: _DrProBottomNavBar(
        currentIndex: _selectedNavIndex,
        onTap: (int index) {
          if (index == 2) {
            _openAiChat();
            return;
          }
          if (_selectedNavIndex == index) {
            return;
          }
          setState(() {
            _selectedNavIndex = index;
          });
        },
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({required this.userName, required this.onNotificationTap});

  final String userName;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final String trimmed = userName.trim();
    final String greetingName = trimmed.isEmpty ? 'Julfikar' : trimmed;

    return Row(
      children: <Widget>[
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x140866E8),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Image.asset(
                'assets/images/drpro_logo.png',
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Hello $greetingName',
                style: const TextStyle(
                  fontSize: 19,
                  letterSpacing: -0.3,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'How can we help you today?',
                style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
        FluidTap(
          onTap: onNotificationTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x08101B33),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: AppColors.darkText,
                ),
              ),
              Positioned(
                right: 3,
                top: 3,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HospitalSearchBar extends StatefulWidget {
  const _HospitalSearchBar({
    required this.controller,
    required this.onSubmitted,
    required this.onVoiceUnavailable,
    this.voiceListenOverride,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onVoiceUnavailable;
  final VoiceListenHandler? voiceListenOverride;

  @override
  State<_HospitalSearchBar> createState() => _HospitalSearchBarState();
}

class _HospitalSearchBarState extends State<_HospitalSearchBar>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.24).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    HapticFeedback.selectionClick();
    if (_isListening) {
      await _stopListening();
      return;
    }

    setState(() => _isListening = true);
    _pulseController.repeat(reverse: true);

    if (widget.voiceListenOverride != null) {
      await widget.voiceListenOverride!(
        onTranscript: (String words) {
          if (!mounted || !_isListening) {
            return;
          }
          final String trimmed = words.trim();
          if (trimmed.isNotEmpty) {
            widget.controller.value = TextEditingValue(
              text: trimmed,
              selection: TextSelection.collapsed(offset: trimmed.length),
            );
          }
        },
        onCompleted: () {
          if (mounted) {
            _stopListening(stopEngine: false);
          }
        },
        onUnavailable: () {
          if (mounted) {
            _stopListening(stopEngine: false);
            widget.onVoiceUnavailable();
          }
        },
      );
      return;
    }

    try {
      final bool available = await _speech.initialize(
        onStatus: (String status) {
          if (!mounted) {
            return;
          }
          if (status == 'done' || status == 'notListening') {
            _stopListening(stopEngine: false);
          }
        },
        onError: (_) {
          if (mounted) {
            _stopListening(stopEngine: false);
          }
        },
      );

      if (!mounted || !_isListening) {
        return;
      }

      if (!available) {
        await _stopListening(stopEngine: false);
        widget.onVoiceUnavailable();
        return;
      }

      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          if (!mounted) {
            return;
          }
          final String words = result.recognizedWords.trim();
          if (words.isNotEmpty) {
            widget.controller.value = TextEditingValue(
              text: words,
              selection: TextSelection.collapsed(offset: words.length),
            );
          }
          if (result.finalResult) {
            _stopListening(stopEngine: false);
          }
        },
        listenOptions: SpeechListenOptions(partialResults: true),
      );
    } catch (_) {
      if (mounted) {
        await _stopListening(stopEngine: false);
        widget.onVoiceUnavailable();
      }
    }
  }

  Future<void> _stopListening({bool stopEngine = true}) async {
    _pulseController.stop();
    _pulseController.reset();
    if (mounted && _isListening) {
      setState(() => _isListening = false);
    }
    if (stopEngine) {
      try {
        await _speech.stop();
      } catch (_) {
        // Safe no-op if speech engine was not active.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = _isListening
        ? const Color(0xFF16A36A)
        : AppColors.primaryEmerald;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: _isListening
            ? const Color(0xFFF0FDF4)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: _isListening ? activeColor : AppColors.border,
          width: _isListening ? 1.5 : 1.0,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _isListening
                ? const Color(0x2216A36A)
                : const Color(0x08101B33),
            blurRadius: _isListening ? 14 : 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: widget.controller,
        onSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: AppColors.darkText),
        decoration: InputDecoration(
          hintText: _isListening
              ? 'Listening... Speak now'
              : 'Search doctors, hospitals, or lab tests...',
          hintStyle: TextStyle(
            fontSize: 13.5,
            fontWeight: _isListening ? FontWeight.w600 : FontWeight.w400,
            color: _isListening ? activeColor : AppColors.secondaryText,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 13,
          ),
          prefixIcon: Icon(Icons.search_rounded, color: activeColor),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggleListening,
              child: Tooltip(
                message: _isListening ? 'Stop listening' : 'Voice search',
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      if (_isListening)
                        ScaleTransition(
                          scale: _pulseScale,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: activeColor.withValues(alpha: 0.22),
                            ),
                          ),
                        ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isListening
                              ? activeColor
                              : Colors.transparent,
                        ),
                        child: Icon(
                          _isListening
                              ? Icons.mic_rounded
                              : Icons.mic_none_rounded,
                          size: 20,
                          color: _isListening
                              ? Colors.white
                              : AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DiagnosticsAndCareStrip extends StatelessWidget {
  const _DiagnosticsAndCareStrip({
    required this.onLabTap,
    required this.onAiTap,
  });

  final VoidCallback onLabTap;
  final VoidCallback onAiTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: FluidTap(
            onTap: onLabTap,
            pressedScale: 0.97,
            child: Container(
              height: 118,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFF3F7FF), Color(0xFFE5EEFE)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFDCE6FA)),
              ),
              child: Stack(
                children: <Widget>[
                  const Positioned(
                    right: -4,
                    top: -4,
                    child: StethoscopeCornerArt(),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Icon(
                        Icons.electric_moped_outlined,
                        size: 24,
                        color: AppColors.primaryEmerald,
                      ),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Full Body Checkup',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkText,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Home pickup • From ₹350',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FluidTap(
            onTap: onAiTap,
            pressedScale: 0.97,
            child: Container(
              height: 118,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFF6F4FF), Color(0xFFEDE8FE)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE4DDFB)),
              ),
              child: Stack(
                children: <Widget>[
                  const Positioned(
                    right: -6,
                    top: -6,
                    child: OutlineHeartCornerArt(),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Icon(
                        Icons.chat_outlined,
                        size: 22,
                        color: Color(0xFF5B5FEF),
                      ),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Symptom Guidance',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkText,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Instant care & help',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DrProBottomNavBar extends StatelessWidget {
  const _DrProBottomNavBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<
    ({String label, IconData activeIcon, IconData inactiveIcon})
  >
  _items = <({String label, IconData activeIcon, IconData inactiveIcon})>[
    (
      label: 'Home',
      activeIcon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
    ),
    (
      label: 'Bookings',
      activeIcon: Icons.calendar_month_rounded,
      inactiveIcon: Icons.calendar_month_outlined,
    ),
    (
      label: 'Nirmanakaya AI',
      activeIcon: Icons.auto_awesome_rounded,
      inactiveIcon: Icons.auto_awesome_outlined,
    ),
    (
      label: 'Health',
      activeIcon: Icons.favorite_rounded,
      inactiveIcon: Icons.favorite_border_rounded,
    ),
    (
      label: 'Profile',
      activeIcon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x12101B33),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: FrostedGlassSurface(
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Row(
                children: List<Widget>.generate(_items.length, (int index) {
                  final item = _items[index];
                  final bool isSelected = index == currentIndex;
                  final bool isCenterAi = index == 2;
                  final Color itemColor = isSelected
                      ? AppColors.primaryEmerald
                      : AppColors.secondaryText;

                  return Expanded(
                    child: FluidTap(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onTap(index);
                      },
                      pressedScale: 0.93,
                      enableHaptic: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          if (!isCenterAi)
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Icon(
                                isSelected
                                    ? item.activeIcon
                                    : item.inactiveIcon,
                                key: ValueKey<bool>(isSelected),
                                size: 22,
                                color: itemColor,
                              ),
                            )
                          else
                            const SizedBox(height: 22),
                          const SizedBox(height: 3),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isCenterAi
                                      ? AppColors.primaryEmerald
                                      : itemColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: isSelected && !isCenterAi ? 20 : 0,
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: AppColors.primaryEmerald,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
