import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/pages/booking_confirmation_page.dart';
import 'package:dr_pro/services/location_and_dialer_service.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Doctor Profile & Appointment Slot Selection screen matching the uploaded
/// reference layout in the unified Medical Blue theme.
class DoctorProfilePage extends StatefulWidget {
  const DoctorProfilePage({
    super.key,
    required this.doctor,
    this.defaultPatientName = 'Julfikar',
  });

  final Doctor doctor;
  final String defaultPatientName;

  @override
  State<DoctorProfilePage> createState() => _DoctorProfilePageState();
}

class _DoctorProfilePageState extends State<DoctorProfilePage> {
  final TextEditingController _reviewController = TextEditingController();
  final GlobalKey<FormState> _reviewFormKey = GlobalKey<FormState>();

  bool _isFavorite = false;
  int _selectedModeIndex = 1; // 0: Video Call, 1: In-Person, 2: Chat
  int _selectedDayIndex = 0;
  late String _selectedTimeSlot;
  int _selectedStars = 5;

  late final List<DateTime> _upcomingDays;

  static const List<({String label, IconData icon})> _modes =
      <({String label, IconData icon})>[
        (label: 'Video Call', icon: Icons.videocam_outlined),
        (label: 'In-Person', icon: Icons.groups_outlined),
        (label: 'Chat', icon: Icons.chat_bubble_outline_rounded),
      ];

  @override
  void initState() {
    super.initState();
    _selectedTimeSlot = widget.doctor.availableSlots.first;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    _upcomingDays = List<DateTime>.generate(
      5,
      (int i) => today.add(Duration(days: i)),
    );
    DoctorStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    DoctorStore.instance.removeListener(_onStoreChanged);
    _reviewController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String _weekdayShort(DateTime d) {
    const List<String> names = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    return names[(d.weekday - 1).clamp(0, 6)];
  }

  String _monthDay(DateTime d) {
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
    return '${months[(d.month - 1).clamp(0, 11)]} ${d.day}';
  }

  Future<void> _callClinic() async {
    final bool launched = await LocationAndDialerService.launchDialer(
      widget.doctor.phoneNumber,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not open device dialer for ${widget.doctor.phoneNumber}.',
            ),
            backgroundColor: AppColors.darkText,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _bookAppointment() {
    if (DoctorStore.instance.isDoctorBooked(widget.doctor.id)) {
      final AppointmentBooking existing = DoctorStore.instance.bookings
          .firstWhere((AppointmentBooking b) => b.doctorId == widget.doctor.id);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) =>
              BookingConfirmationPage(booking: existing),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    final AppointmentBooking booking = DoctorStore.instance
        .quickBookFromProfile(
          widget.doctor,
          date: _upcomingDays[_selectedDayIndex],
          timeSlot: _selectedTimeSlot,
          consultationType: _modes[_selectedModeIndex].label,
        );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Booked with ${widget.doctor.name} (${booking.bookingId}) • Sent to clinic',
          ),
          backgroundColor: AppColors.primaryEmerald,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _submitReview() {
    if (_reviewFormKey.currentState?.validate() != true) {
      return;
    }
    DoctorStore.instance.addReview(
      doctorId: widget.doctor.id,
      patientName: widget.defaultPatientName,
      rating: _selectedStars,
      feedback: _reviewController.text,
    );
    _reviewController.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully.'),
          backgroundColor: AppColors.primaryEmerald,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final Doctor doc = widget.doctor;
    final double avgRating = DoctorStore.instance.averageRatingForDoctor(doc);
    final int totalReviews = DoctorStore.instance.reviewCountForDoctor(doc);
    final List<DoctorReview> reviews = DoctorStore.instance.reviewsForDoctor(
      doc.id,
    );
    final bool canSubmitReview = DoctorStore.instance
        .hasEligibleCompletedBooking(doc.id);
    final bool isBooked = DoctorStore.instance.isDoctorBooked(doc.id);

    return Scaffold(
      backgroundColor: AppColors.cardBackground,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Container(
              height: 256,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFFE7EFFD), Color(0xFFD6E4FC)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: <Widget>[
                    // Centered doctor portrait / avatar
                    Positioned.fill(
                      top: 8,
                      child: Image.asset(
                        'assets/images/welcome_doctor.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                    // Top-left back button
                    Positioned(
                      top: 8,
                      left: 16,
                      child: _CircleActionButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                    // Top-right favorite button
                    Positioned(
                      top: 8,
                      right: 16,
                      child: _CircleActionButton(
                        icon: _isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: _isFavorite
                            ? AppColors.primaryEmerald
                            : AppColors.darkText,
                        onTap: () => setState(() => _isFavorite = !_isFavorite),
                      ),
                    ),
                    // Top Rated badge
                    Positioned(
                      left: 16,
                      bottom: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x142B6EF2),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.star_outline_rounded,
                              size: 14,
                              color: AppColors.primaryEmerald,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Top Rated',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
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
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -16),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Doctor Name + Speciality + Rating & Experience
                    Text(
                      doc.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.health_and_safety_outlined,
                          size: 16,
                          color: AppColors.primaryEmerald,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${doc.speciality} • ${doc.hospitalName}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$avgRating',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '($totalReviews reviews)',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              '${doc.experienceYears}+ Years',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText,
                              ),
                            ),
                            const Text(
                              'Experience',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 3 Consultation Mode Tiles: Video Call / In-Person / Chat
                    Row(
                      children: List<Widget>.generate(_modes.length, (int i) {
                        final mode = _modes[i];
                        final bool selected = _selectedModeIndex == i;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: i == _modes.length - 1 ? 0 : 10,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () =>
                                  setState(() => _selectedModeIndex = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.lightMint
                                      : AppColors.creamBackground,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryEmerald
                                        : AppColors.border,
                                  ),
                                ),
                                child: Column(
                                  children: <Widget>[
                                    Icon(
                                      mode.icon,
                                      size: 22,
                                      color: selected
                                          ? AppColors.primaryEmerald
                                          : AppColors.darkText,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      mode.label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? AppColors.primaryEmerald
                                            : AppColors.darkText,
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
                    const SizedBox(height: 20),

                    // About Doctor
                    const Text(
                      'About Doctor',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      doc.about,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Specializations
                    const Text(
                      'Specializations',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: doc.services.map((String service) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.creamBackground,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            service,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Available Slots (5 date cards + time chips)
                    const Text(
                      'Available Slots',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: List<Widget>.generate(_upcomingDays.length, (
                        int index,
                      ) {
                        final DateTime day = _upcomingDays[index];
                        final bool selected = index == _selectedDayIndex;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: index == _upcomingDays.length - 1 ? 0 : 8,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () =>
                                  setState(() => _selectedDayIndex = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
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
                                child: Column(
                                  children: <Widget>[
                                    Text(
                                      _weekdayShort(day),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : AppColors.darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      _monthDay(day),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? Colors.white
                                            : AppColors.secondaryText,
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
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: doc.availableSlots.map((String slot) {
                        final bool selected = slot == _selectedTimeSlot;
                        return ChoiceChip(
                          label: Text(slot),
                          selected: selected,
                          selectedColor: AppColors.lightMint,
                          backgroundColor: AppColors.creamBackground,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primaryEmerald
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? AppColors.primaryEmerald
                                : AppColors.darkText,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedTimeSlot = slot),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Clinic Address & Call Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.creamBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primaryEmerald,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${doc.hospitalName} • Fee ₹${doc.consultationFee}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                Text(
                                  doc.address,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: _callClinic,
                            tooltip: 'Call Now',
                            icon: const Icon(
                              Icons.call_rounded,
                              color: AppColors.primaryEmerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Patient Reviews & Ratings Section
                    _ReviewsSection(
                      averageRating: avgRating,
                      totalReviews: totalReviews,
                      reviews: reviews,
                      canSubmitReview: canSubmitReview,
                      selectedStars: _selectedStars,
                      onStarsChanged: (int s) =>
                          setState(() => _selectedStars = s),
                      reviewController: _reviewController,
                      formKey: _reviewFormKey,
                      onSubmitReview: _submitReview,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: FrostedGlassSurface(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: SafeArea(
            top: false,
            child: FluidTap(
              onTap: _bookAppointment,
              child: Container(
                height: 54,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isBooked
                      ? AppColors.lightMint
                      : AppColors.primaryEmerald,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      isBooked ? 'Booked ✓' : 'Book Appointment',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isBooked
                            ? AppColors.primaryEmerald
                            : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isBooked
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_rounded,
                      size: 20,
                      color: isBooked ? AppColors.primaryEmerald : Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.darkText,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: const Color(0x1A2B6EF2),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({
    required this.averageRating,
    required this.totalReviews,
    required this.reviews,
    required this.canSubmitReview,
    required this.selectedStars,
    required this.onStarsChanged,
    required this.reviewController,
    required this.formKey,
    required this.onSubmitReview,
  });

  final double averageRating;
  final int totalReviews;
  final List<DoctorReview> reviews;
  final bool canSubmitReview;
  final int selectedStars;
  final ValueChanged<int> onStarsChanged;
  final TextEditingController reviewController;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSubmitReview;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Patient Reviews & Ratings • $averageRating★ ($totalReviews)',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 12),
          ...reviews.map((DoctorReview review) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.creamBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            review.patientName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                        if (review.isDemoVerified)
                          const Text(
                            'Verified Patient',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryEmerald,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      review.feedback,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (!canSubmitReview)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Reviews can only be submitted after completing an appointment with this doctor.',
                style: TextStyle(fontSize: 11.5, color: AppColors.darkText),
              ),
            )
          else
            Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: List<Widget>.generate(5, (int idx) {
                      final int star = idx + 1;
                      return IconButton(
                        onPressed: () => onStarsChanged(star),
                        icon: Icon(
                          star <= selectedStars
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: AppColors.primaryEmerald,
                        ),
                      );
                    }),
                  ),
                  TextFormField(
                    controller: reviewController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Share your consultation experience...',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? val) {
                      if (val == null || val.trim().length < 5) {
                        return 'Please write at least 5 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: onSubmitReview,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryEmerald,
                    ),
                    child: const Text('Submit Review'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
