import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/services/auth_session_service.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Supported patient profile avatar styles for quick personalization.
class ProfileAvatarOption {
  const ProfileAvatarOption({
    required this.id,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    this.icon,
  });

  final String id;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final IconData? icon;
}

const List<ProfileAvatarOption> kProfileAvatarOptions = <ProfileAvatarOption>[
  ProfileAvatarOption(
    id: '',
    label: 'Initials',
    bgColor: AppColors.primaryEmerald,
    fgColor: Colors.white,
  ),
  ProfileAvatarOption(
    id: 'blue_care',
    label: 'Patient',
    bgColor: Color(0xFFEAF2FE),
    fgColor: AppColors.primaryEmerald,
    icon: Icons.person_rounded,
  ),
  ProfileAvatarOption(
    id: 'emerald_pulse',
    label: 'Wellness',
    bgColor: Color(0xFFECFDF5),
    fgColor: AppColors.successGreen,
    icon: Icons.favorite_rounded,
  ),
  ProfileAvatarOption(
    id: 'navy_shield',
    label: 'Verified',
    bgColor: Color(0xFFE0E7FF),
    fgColor: Color(0xFF3730A3),
    icon: Icons.verified_user_rounded,
  ),
  ProfileAvatarOption(
    id: 'teal_care',
    label: 'Health+',
    bgColor: Color(0xFFE0F2FE),
    fgColor: Color(0xFF0284C7),
    icon: Icons.health_and_safety_rounded,
  ),
];

/// Reusable patient avatar renderer matching both the Profile Banner and Edit Form.
class PatientProfileAvatar extends StatelessWidget {
  const PatientProfileAvatar({
    super.key,
    required this.name,
    required this.avatarId,
    this.radius = 34,
    this.borderColor = Colors.white,
    this.borderWidth = 2.5,
  });

  final String name;
  final String avatarId;
  final double radius;
  final Color borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final ProfileAvatarOption option = kProfileAvatarOptions.firstWhere(
      (ProfileAvatarOption item) => item.id == avatarId,
      orElse: () => kProfileAvatarOptions.first,
    );
    final String initial = name.trim().isEmpty
        ? 'J'
        : name.trim()[0].toUpperCase();

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: option.bgColor,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1A101B33),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: option.icon != null
          ? Icon(option.icon, size: radius * 0.96, color: option.fgColor)
          : Text(
              initial,
              style: TextStyle(
                fontSize: radius * 0.72,
                fontWeight: FontWeight.w800,
                color: option.fgColor,
              ),
            ),
    );
  }
}

/// Dedicated Edit Profile page pre-populated with current patient details.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.initialProfile});

  final UserProfile initialProfile;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  late String _selectedGender;
  late String _selectedAvatarId;
  bool _isSaving = false;

  static const List<String> _genderOptions = <String>[
    'Male',
    'Female',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialProfile.name);
    _ageController = TextEditingController(
      text: widget.initialProfile.age.toString(),
    );
    _phoneController = TextEditingController(text: widget.initialProfile.phone);
    _emailController = TextEditingController(text: widget.initialProfile.email);

    _selectedGender = _genderOptions.contains(widget.initialProfile.gender)
        ? widget.initialProfile.gender
        : 'Male';
    _selectedAvatarId = widget.initialProfile.avatarId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_isSaving || _formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
    });

    final UserProfile updatedProfile = UserProfile(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _selectedGender,
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      avatarId: _selectedAvatarId,
    );

    await AuthSessionService.instance.saveLoginSession(updatedProfile);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        backgroundColor: AppColors.creamBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(false),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.darkText,
          ),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              // Profile Picture Update Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0A101B33),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: <Widget>[
                    PatientProfileAvatar(
                      name: _nameController.text.trim().isEmpty
                          ? widget.initialProfile.name
                          : _nameController.text.trim(),
                      avatarId: _selectedAvatarId,
                      radius: 42,
                      borderColor: AppColors.lightMint,
                      borderWidth: 3,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Profile Picture',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Select an avatar style for your patient profile',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: kProfileAvatarOptions.map((
                          ProfileAvatarOption option,
                        ) {
                          final bool isSelected =
                              option.id == _selectedAvatarId;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: FluidTap(
                              onTap: () {
                                setState(() {
                                  _selectedAvatarId = option.id;
                                });
                              },
                              child: Column(
                                children: <Widget>[
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primaryEmerald
                                            : Colors.transparent,
                                        width: 2.2,
                                      ),
                                    ),
                                    child: PatientProfileAvatar(
                                      name: _nameController.text.trim().isEmpty
                                          ? widget.initialProfile.name
                                          : _nameController.text.trim(),
                                      avatarId: option.id,
                                      radius: 22,
                                      borderColor: AppColors.border,
                                      borderWidth: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    option.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primaryEmerald
                                          : AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Personal Details Form Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0A101B33),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Personal Details',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      decoration: _inputDecoration(
                        label: 'Full Name',
                        icon: Icons.person_outline_rounded,
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().length < 2) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration: _inputDecoration(
                              label: 'Age',
                              icon: Icons.cake_outlined,
                            ),
                            validator: (String? value) {
                              final int? parsed = int.tryParse(
                                value?.trim() ?? '',
                              );
                              if (parsed == null ||
                                  parsed < 1 ||
                                  parsed > 120) {
                                return 'Enter valid age';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedGender,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              label: 'Gender',
                              icon: Icons.wc_rounded,
                            ),
                            items: _genderOptions.map((String gender) {
                              return DropdownMenuItem<String>(
                                value: gender,
                                child: Text(
                                  gender,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (String? value) {
                              if (value != null) {
                                setState(() {
                                  _selectedGender = value;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration(
                        label: 'Phone Number',
                        icon: Icons.phone_outlined,
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().length < 7) {
                          return 'Enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        label: 'Email Address',
                        icon: Icons.mail_outline_rounded,
                      ),
                      validator: (String? value) {
                        final String trimmed = value?.trim() ?? '';
                        if (trimmed.isNotEmpty && !trimmed.contains('@')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkText,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryEmerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _isSaving ? 'Saving...' : 'Save Changes',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20, color: AppColors.primaryEmerald),
      filled: true,
      fillColor: AppColors.creamBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
