import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/pages/home_page.dart';
import 'package:dr_pro/services/auth_session_service.dart';
import 'package:dr_pro/theme/app_colors.dart';

/// Multi-step ("Next -> Next -> Finish") Name & Health Details onboarding page
/// with animated step transitions and progress indicators.
class OnboardingDetailsPage extends StatefulWidget {
  const OnboardingDetailsPage({
    super.key,
    this.initialName = 'Julfikar',
    this.initialPhone = '',
    this.initialEmail = '',
  });

  final String initialName;
  final String initialPhone;
  final String initialEmail;

  @override
  State<OnboardingDetailsPage> createState() => _OnboardingDetailsPageState();
}

class _OnboardingDetailsPageState extends State<OnboardingDetailsPage> {
  static const int _totalSteps = 3;

  final GlobalKey<FormState> _step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _step2FormKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final TextEditingController _ageController = TextEditingController(
    text: '26',
  );

  int _currentStep = 0;
  bool _movingForward = true;
  String _selectedGender = 'Male';
  String _selectedBloodGroup = 'O+';
  String _selectedGoal = 'General Checkup';

  static const List<String> _genders = <String>['Male', 'Female', 'Other'];
  static const List<String> _bloodGroups = <String>[
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];
  static const List<({String title, String subtitle, IconData icon})> _goals =
      <({String title, String subtitle, IconData icon})>[
        (
          title: 'General Checkup',
          subtitle: 'Routine doctor visits & preventive care',
          icon: Icons.medical_services_outlined,
        ),
        (
          title: 'Fitness & Yoga',
          subtitle: 'Daily wellness, posture & active habits',
          icon: Icons.fitness_center_rounded,
        ),
        (
          title: 'Lab Diagnostics',
          subtitle: 'Home sample pickup & digital reports',
          icon: Icons.biotech_outlined,
        ),
        (
          title: 'AI Health Support',
          subtitle: '24/7 symptom check & helpline guidance',
          icon: Icons.auto_awesome_rounded,
        ),
      ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0 && _step1FormKey.currentState?.validate() != true) {
      return;
    }
    if (_currentStep == 1 && _step2FormKey.currentState?.validate() != true) {
      return;
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _movingForward = true;
        _currentStep++;
      });
    } else {
      _finishOnboarding();
    }
  }

  void _previousStep() {
    if (_currentStep == 0) {
      return;
    }
    setState(() {
      _movingForward = false;
      _currentStep--;
    });
  }

  Future<void> _finishOnboarding() async {
    final String name = _nameController.text.trim().isEmpty
        ? 'Julfikar'
        : _nameController.text.trim();
    final int age = int.tryParse(_ageController.text.trim()) ?? 26;
    final String phone = _phoneController.text.trim().isEmpty
        ? '+91 98300 11223'
        : _phoneController.text.trim();
    final UserProfile profile = UserProfile(
      name: name,
      age: age,
      gender: _selectedGender,
      phone: phone,
      email: widget.initialEmail,
    );
    await AuthSessionService.instance.saveLoginSession(profile);
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) {
              return HomePage(userName: name);
            },
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 0.05),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                  child: child,
                ),
              );
            },
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String displayName = _nameController.text.trim().isEmpty
        ? 'J'
        : _nameController.text.trim()[0].toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        backgroundColor: AppColors.creamBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep > 0
            ? IconButton(
                onPressed: _previousStep,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: AppColors.darkText,
                ),
              )
            : null,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Step ${_currentStep + 1} of $_totalSteps',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryEmerald,
            ),
          ),
        ),
        centerTitle: true,
        actions: <Widget>[
          TextButton(
            onPressed: _finishOnboarding,
            child: const Text(
              'Skip',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: List<Widget>.generate(_totalSteps, (int index) {
                  final bool isActive = index <= _currentStep;
                  return Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      height: 6,
                      margin: EdgeInsets.only(
                        right: index == _totalSteps - 1 ? 0 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primaryEmerald
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        final double direction = _movingForward ? 0.12 : -0.12;
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: Offset(direction, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                  child: _buildStepContent(displayName),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.cardBackground,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: <Widget>[
                  if (_currentStep > 0) ...<Widget>[
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: _previousStep,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryEmerald,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Back',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _nextStep,
                        icon: Icon(
                          _currentStep == _totalSteps - 1
                              ? Icons.check_circle_outline_rounded
                              : Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                        label: Text(
                          _currentStep == _totalSteps - 1
                              ? 'Finish & Continue'
                              : 'Next',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryEmerald,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(String displayInitial) {
    switch (_currentStep) {
      case 0:
        return Form(
          key: _step1FormKey,
          child: Column(
            key: const ValueKey<int>(0),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Tell Us Your Name',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'We will personalize your NIRMANAKAYA HEALTCARE clinic dashboard and health records.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0A101B33),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.primaryEmerald,
                              child: Text(
                                displayInitial,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Positioned(
                              right: -2,
                              bottom: -2,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: AppColors.successGreen,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 11,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _nameController.text.trim().isEmpty
                                    ? 'Your Patient Profile'
                                    : _nameController.text.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.darkText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Basic patient identity & contact info',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _nameController,
                      onChanged: (_) => setState(() {}),
                      textCapitalization: TextCapitalization.words,
                      decoration: _fieldDecoration(
                        label: 'Full Name',
                        hint: 'Enter your name',
                        icon: Icons.person_outline_rounded,
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _fieldDecoration(
                        label: 'Contact Number',
                        hint: '+91 98300 XXXXX',
                        icon: Icons.phone_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      case 1:
        return Form(
          key: _step2FormKey,
          child: Column(
            key: const ValueKey<int>(1),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Health Profile Details',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Helps Nirmanakaya AI and doctors tailor recommendations for you.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0A101B33),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: _fieldDecoration(
                        label: 'Age (Years)',
                        hint: 'e.g. 26',
                        icon: Icons.cake_outlined,
                      ),
                      validator: (String? value) {
                        final int? age = int.tryParse(value?.trim() ?? '');
                        if (age == null || age < 1 || age > 120) {
                          return 'Enter a valid age between 1 and 120';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Gender',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _genders.map((String gender) {
                        final bool selected = _selectedGender == gender;
                        final IconData genderIcon = switch (gender) {
                          'Male' => Icons.male_rounded,
                          'Female' => Icons.female_rounded,
                          _ => Icons.transgender_rounded,
                        };
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: gender == _genders.last ? 0 : 8,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                setState(() {
                                  _selectedGender = gender;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primaryEmerald
                                      : AppColors.creamBackground,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryEmerald
                                        : AppColors.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Icon(
                                      genderIcon,
                                      size: 16,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.primaryEmerald,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        gender,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.darkText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Blood Group',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _bloodGroups.map((String group) {
                        final bool selected = _selectedBloodGroup == group;
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setState(() {
                              _selectedBloodGroup = group;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 58,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primaryEmerald
                                  : AppColors.lightMint,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primaryEmerald
                                    : const Color(0xFFD6E5FD),
                              ),
                            ),
                            child: Text(
                              group,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: selected
                                    ? Colors.white
                                    : AppColors.primaryEmerald,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      default:
        return Column(
          key: const ValueKey<int>(2),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Primary Care Goal',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Choose what you want to focus on first, then enter your NIRMANAKAYA HEALTCARE Home Screen.',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 18),
            ..._goals.map((goal) {
              final bool selected = _selectedGoal == goal.title;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() {
                      _selectedGoal = goal.title;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.lightMint
                          : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryEmerald
                            : AppColors.border,
                        width: selected ? 1.5 : 1,
                      ),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x08101B33),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primaryEmerald
                                : AppColors.lightMint,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            goal.icon,
                            size: 21,
                            color: selected
                                ? Colors.white
                                : AppColors.primaryEmerald,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                goal.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.darkText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                goal.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: selected
                              ? AppColors.primaryEmerald
                              : AppColors.border,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: AppColors.lightGreenGradient,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD6E5FD)),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCFCE7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 18,
                      color: AppColors.successGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${_nameController.text.trim().isEmpty ? 'Julfikar' : _nameController.text.trim()} • ${_ageController.text.trim()} yrs • $_selectedGender • $_selectedBloodGroup',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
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

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.cardBackground,
      prefixIcon: Icon(icon, color: AppColors.primaryEmerald, size: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primaryEmerald,
          width: 1.5,
        ),
      ),
    );
  }
}
