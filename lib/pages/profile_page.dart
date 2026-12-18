import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/data/lab_repository.dart';
import 'package:dr_pro/pages/auth_page.dart';
import 'package:dr_pro/pages/bookings_page.dart';
import 'package:dr_pro/pages/edit_profile_page.dart';
import 'package:dr_pro/services/auth_session_service.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Patient Profile page displaying the profile banner, editable personal
/// information, booking shortcuts, and account logout controls.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    DoctorStore.instance.addListener(_onStoreChanged);
    LabStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    DoctorStore.instance.removeListener(_onStoreChanged);
    LabStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openBookingsSection(int section) {
    Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) =>
            BookingsPage(initialSection: section, showBackButton: true),
      ),
    );
  }

  Future<void> _openEditProfile(UserProfile profile) async {
    final bool? updated = await Navigator.of(context).push<bool>(
      FluidPageRoute<bool>(
        builder: (BuildContext context) =>
            EditProfilePage(initialProfile: profile),
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.darkText,
            content: const Text('Profile updated successfully'),
          ),
        );
    }
  }

  Future<void> _confirmAndLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Log Out',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.darkText,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out of your NIRMANAKAYA HEALTCARE account?',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await AuthSessionService.instance.logout();
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      FluidPageRoute<void>(builder: (BuildContext context) => const AuthPage()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final UserProfile profile = DoctorStore.instance.userProfile;
    final int doctorCount = DoctorStore.instance.bookings.length;
    final int labCount = LabStore.instance.labBookings.length;

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        backgroundColor: AppColors.creamBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Patient Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: AppColors.darkText,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
          children: <Widget>[
            // Premium Profile Banner using primary/secondary brand palette
            _ProfileHeaderBanner(
              profile: profile,
              onEditTap: () => _openEditProfile(profile),
            ),
            const SizedBox(height: 16),
            // Personal Information Header + Action
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'Personal Information',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FluidTap(
                  onTap: () => _openEditProfile(profile),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.edit_outlined,
                          size: 15,
                          color: AppColors.primaryEmerald,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(20),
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
                  _ProfileInfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Full Name',
                    value: profile.name,
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileInfoRow(
                    icon: Icons.cake_outlined,
                    label: 'Age',
                    value: '${profile.age} years',
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileInfoRow(
                    icon: Icons.wc_rounded,
                    label: 'Gender',
                    value: profile.gender,
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileInfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone Number',
                    value: profile.phone,
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileInfoRow(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email Address',
                    value: profile.email.isEmpty
                        ? 'Not provided'
                        : profile.email,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'My Bookings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 10),
            _BookingShortcutCard(
              icon: Icons.medical_services_rounded,
              iconBgColor: AppColors.lightMint,
              iconColor: AppColors.primaryEmerald,
              title: 'Doctor Appointments',
              subtitle:
                  '$doctorCount booked appointment${doctorCount == 1 ? '' : 's'}',
              count: doctorCount,
              onTap: () => _openBookingsSection(0),
            ),
            const SizedBox(height: 10),
            _BookingShortcutCard(
              icon: Icons.biotech_rounded,
              iconBgColor: const Color(0xFFECFDF5),
              iconColor: AppColors.successGreen,
              title: 'Lab Test Bookings',
              subtitle: '$labCount booked test${labCount == 1 ? '' : 's'}',
              count: labCount,
              onTap: () => _openBookingsSection(1),
            ),
            const SizedBox(height: 24),
            FluidTap(
              onTap: _confirmAndLogout,
              pressedScale: 0.985,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.logout_rounded,
                      size: 19,
                      color: Color(0xFFDC2626),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeaderBanner extends StatelessWidget {
  const _ProfileHeaderBanner({required this.profile, required this.onEditTap});

  final UserProfile profile;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primaryEmerald, AppColors.secondaryGreen],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2B0866E8),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -28,
            top: -28,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            right: 28,
            bottom: -36,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    GestureDetector(
                      onTap: onEditTap,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          PatientProfileAvatar(
                            name: profile.name,
                            avatarId: profile.avatarId,
                            radius: 34,
                            borderColor: Colors.white,
                            borderWidth: 2.5,
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryEmerald,
                                  width: 1.5,
                                ),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x24101B33),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 13,
                                color: AppColors.primaryEmerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${profile.age} yrs • ${profile.gender}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.phone_rounded,
                                size: 13.5,
                                color: Colors.white.withValues(alpha: 0.90),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  profile.phone,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FluidTap(
                  onTap: onEditTap,
                  pressedScale: 0.98,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x14101B33),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.edit_rounded,
                          size: 15,
                          color: AppColors.primaryEmerald,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Edit Profile',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryEmerald,
                          ),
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

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryEmerald),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingShortcutCard extends StatelessWidget {
  const _BookingShortcutCard({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String subtitle;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FluidTap(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0A101B33),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 22, color: iconColor),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
