import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/services/location_and_dialer_service.dart';
import 'package:dr_pro/theme/app_colors.dart';

/// Displays demo appointment confirmation details and actions.
class BookingConfirmationPage extends StatefulWidget {
  const BookingConfirmationPage({super.key, required this.booking});

  final AppointmentBooking booking;

  @override
  State<BookingConfirmationPage> createState() =>
      _BookingConfirmationPageState();
}

class _BookingConfirmationPageState extends State<BookingConfirmationPage> {
  @override
  void initState() {
    super.initState();
    DoctorStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    DoctorStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  AppointmentBooking get _currentBooking {
    return DoctorStore.instance.bookings.firstWhere(
      (AppointmentBooking b) => b.bookingId == widget.booking.bookingId,
      orElse: () => widget.booking,
    );
  }

  String _formatDate(DateTime date) {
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
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _callClinic() async {
    final bool launched = await LocationAndDialerService.launchDialer(
      _currentBooking.doctorPhone,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not open device dialer for ${_currentBooking.doctorPhone}.',
            ),
            backgroundColor: AppColors.darkText,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _showAppointmentDetails() async {
    final AppointmentBooking booking = _currentBooking;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Appointment Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 12),
                _RowItem(label: 'Booking ID', value: booking.bookingId),
                _RowItem(
                  label: 'Patient',
                  value:
                      '${booking.patientName} (${booking.age} yrs, ${booking.gender})',
                ),
                _RowItem(label: 'Mobile', value: booking.mobile),
                _RowItem(label: 'Doctor', value: booking.doctorName),
                _RowItem(label: 'Clinic', value: booking.hospitalName),
                _RowItem(
                  label: 'Schedule',
                  value: '${_formatDate(booking.date)} • ${booking.timeSlot}',
                ),
                _RowItem(label: 'Type', value: booking.consultationType),
                _RowItem(label: 'Symptoms', value: booking.symptoms),
                if (booking.notes.isNotEmpty)
                  _RowItem(label: 'Notes', value: booking.notes),
                _RowItem(label: 'Status', value: booking.status),
                const SizedBox(height: 12),
                if (!booking.isCompletedForReview)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        DoctorStore.instance.markBookingCompleted(
                          booking.bookingId,
                        );
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Visit marked completed. Prescription and review options are now available.',
                              ),
                              backgroundColor: AppColors.primaryEmerald,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: const Text('Mark Visit Completed'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryEmerald,
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppointmentBooking booking = _currentBooking;

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        backgroundColor: AppColors.creamBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Booking Confirmation',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.lightGreenGradient,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: <Widget>[
                    const CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.primaryEmerald,
                      child: Icon(
                        Icons.check_rounded,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Booking Confirmation',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Booking ID: ${booking.bookingId}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Your appointment has been scheduled with the clinic. Please arrive 10 minutes before your slot.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: <Widget>[
                    _RowItem(label: 'Patient Name', value: booking.patientName),
                    _RowItem(label: 'Doctor Name', value: booking.doctorName),
                    _RowItem(
                      label: 'Hospital / Clinic',
                      value: booking.hospitalName,
                    ),
                    _RowItem(
                      label: 'Date & Time',
                      value:
                          '${_formatDate(booking.date)} • ${booking.timeSlot}',
                    ),
                    _RowItem(
                      label: 'Consultation Fee',
                      value: '₹${booking.consultationFee}',
                    ),
                    _RowItem(
                      label: 'Appointment Status',
                      value: booking.status,
                      highlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _showAppointmentDetails,
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: const Text(
                    'View Appointment',
                    style: TextStyle(fontWeight: FontWeight.w700),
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
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  if (booking.doctorPhone.isNotEmpty) ...<Widget>[
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: _callClinic,
                          icon: const Icon(Icons.call_rounded, size: 18),
                          label: const Text('Call Clinic'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryEmerald,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).popUntil((Route<dynamic> route) => route.isFirst);
                        },
                        icon: const Icon(Icons.home_outlined, size: 18),
                        label: const Text('Back to Home'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkText,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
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
}

class _RowItem extends StatelessWidget {
  const _RowItem({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: highlight
                    ? AppColors.primaryEmerald
                    : AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
