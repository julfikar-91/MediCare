import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/data/lab_repository.dart';
import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/models/lab_test_models.dart';
import 'package:dr_pro/pages/booking_confirmation_page.dart';
import 'package:dr_pro/pages/lab_test_detail_page.dart';
import 'package:dr_pro/pages/medical_record_viewers.dart';
import 'package:dr_pro/services/medical_document_service.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Dedicated Bookings page showing Doctor Appointments and Lab Test Bookings,
/// automatically ordering Upcoming bookings at the top and Completed/Cancelled below.
class BookingsPage extends StatefulWidget {
  const BookingsPage({
    super.key,
    this.initialSection = 0,
    this.showBackButton = false,
  });

  /// 0 = All / Doctor Appointments first, 1 = Lab Test Bookings focused
  final int initialSection;
  final bool showBackButton;

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  late int _sectionFilter; // 0 = All, 1 = Doctors, 2 = Lab Tests

  @override
  void initState() {
    super.initState();
    _sectionFilter = widget.initialSection == 1 ? 2 : 0;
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

  int _statusPriority(String status) {
    final String s = status.toLowerCase();
    if (s.contains('cancelled')) {
      return 2;
    }
    if (s.contains('completed')) {
      return 1;
    }
    return 0;
  }

  bool _isUpcomingStatus(String status) => _statusPriority(status) == 0;

  bool _isCompletedStatus(String status) =>
      status.toLowerCase().contains('completed');

  void _openPrescription(AppointmentBooking booking) {
    final prescription = DoctorStore.instance.prescriptionForBooking(booking);
    Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) =>
            PrescriptionViewerPage(prescription: prescription),
      ),
    );
  }

  Future<void> _downloadPrescription(AppointmentBooking booking) async {
    try {
      final prescription = DoctorStore.instance.prescriptionForBooking(booking);
      final String path = await MedicalDocumentService.instance
          .downloadPrescription(prescription);
      if (!mounted) {
        return;
      }
      final String fileName = path.split(RegExp(r'[/\\]')).last;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.successGreen,
            content: Text('Prescription downloaded: $fileName'),
          ),
        );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Unable to download prescription right now.'),
          ),
        );
    }
  }

  Future<void> _sharePrescription(AppointmentBooking booking) async {
    try {
      final prescription = DoctorStore.instance.prescriptionForBooking(booking);
      await MedicalDocumentService.instance.sharePrescription(prescription);
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Unable to share prescription right now.'),
          ),
        );
    }
  }

  void _openLabReport(LabBooking booking) {
    final report = LabStore.instance.reportForBooking(booking);
    Navigator.of(context).push(
      FluidPageRoute<void>(
        builder: (BuildContext context) => LabReportViewerPage(report: report),
      ),
    );
  }

  Future<void> _downloadLabReport(LabBooking booking) async {
    try {
      final report = LabStore.instance.reportForBooking(booking);
      final String path = await MedicalDocumentService.instance
          .downloadLabReport(report);
      if (!mounted) {
        return;
      }
      final String fileName = path.split(RegExp(r'[/\\]')).last;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.successGreen,
            content: Text('Lab report downloaded: $fileName'),
          ),
        );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Unable to download lab report right now.'),
          ),
        );
    }
  }

  Future<void> _shareLabReport(LabBooking booking) async {
    try {
      final report = LabStore.instance.reportForBooking(booking);
      await MedicalDocumentService.instance.shareLabReport(report);
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Unable to share lab report right now.'),
          ),
        );
    }
  }

  Doctor? _findDoctor(String doctorId) {
    for (final Doctor d in DoctorStore.demoDoctors) {
      if (d.id == doctorId) {
        return d;
      }
    }
    return null;
  }

  LabTest? _findLabTest(String testId) {
    for (final LabTest t in LabStore.demoLabTests) {
      if (t.id == testId) {
        return t;
      }
    }
    return null;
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

  Future<void> _rescheduleDoctorBooking(AppointmentBooking booking) async {
    final Doctor? doc = _findDoctor(booking.doctorId);
    final List<String> slots =
        doc?.availableSlots ??
        const <String>['10:30 AM', '05:30 PM', '07:00 PM'];
    DateTime pickedDate = booking.date;
    String pickedSlot = slots.contains(booking.timeSlot)
        ? booking.timeSlot
        : slots.first;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Reschedule ${booking.doctorName}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final DateTime now = DateTime.now();
                        final DateTime today = DateTime(
                          now.year,
                          now.month,
                          now.day,
                        );
                        final DateTime? chosen = await showDatePicker(
                          context: context,
                          initialDate: pickedDate.isBefore(today)
                              ? today
                              : pickedDate,
                          firstDate: today,
                          lastDate: today.add(const Duration(days: 60)),
                        );
                        if (chosen != null) {
                          setSheetState(() => pickedDate = chosen);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.creamBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.calendar_month_rounded,
                              color: AppColors.primaryEmerald,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _formatDate(pickedDate),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              'Change Date',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryEmerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: slots.map((String s) {
                        final bool selected = s == pickedSlot;
                        return ChoiceChip(
                          label: Text(s),
                          selected: selected,
                          selectedColor: AppColors.lightMint,
                          onSelected: (_) =>
                              setSheetState(() => pickedSlot = s),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton(
                        onPressed: () {
                          DoctorStore.instance.rescheduleBooking(
                            bookingId: booking.bookingId,
                            newDate: pickedDate,
                            newSlot: pickedSlot,
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(this.context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Rescheduled to ${_formatDate(pickedDate)} at $pickedSlot',
                                ),
                                backgroundColor: AppColors.primaryEmerald,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryEmerald,
                        ),
                        child: const Text('Save New Slot'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<AppointmentBooking> doctorBookings =
        List<AppointmentBooking>.of(DoctorStore.instance.bookings)..sort(
          (AppointmentBooking a, AppointmentBooking b) =>
              _statusPriority(a.status).compareTo(_statusPriority(b.status)),
        );
    final List<LabBooking> labBookings =
        List<LabBooking>.of(LabStore.instance.labBookings)..sort(
          (LabBooking a, LabBooking b) =>
              _statusPriority(a.status).compareTo(_statusPriority(b.status)),
        );

    final bool showDoctors = _sectionFilter == 0 || _sectionFilter == 1;
    final bool showLabs = _sectionFilter == 0 || _sectionFilter == 2;

    final bool isEmpty =
        (showDoctors ? doctorBookings.isEmpty : true) &&
        (showLabs ? labBookings.isEmpty : true);

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        backgroundColor: AppColors.creamBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: widget.showBackButton,
        leading: widget.showBackButton
            ? IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: AppColors.darkText,
                ),
              )
            : null,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      <({int id, String label})>[
                        (id: 0, label: 'All'),
                        (id: 1, label: 'Doctor Appointments'),
                        (id: 2, label: 'Lab Test Bookings'),
                      ].map((tab) {
                        final bool selected = _sectionFilter == tab.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(tab.label),
                            selected: selected,
                            selectedColor: AppColors.lightMint,
                            side: const BorderSide(color: AppColors.border),
                            labelStyle: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primaryEmerald
                                  : AppColors.darkText,
                            ),
                            onSelected: (_) =>
                                setState(() => _sectionFilter = tab.id),
                          ),
                        );
                      }).toList(),
                ),
              ),
            ),
            Expanded(
              child: isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: AppColors.lightMint,
                              child: Icon(
                                Icons.calendar_month_outlined,
                                size: 32,
                                color: AppColors.primaryEmerald,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No bookings yet',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Your booked doctor appointments and lab tests will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
                      children: <Widget>[
                        if (showDoctors &&
                            doctorBookings.isNotEmpty) ...<Widget>[
                          const Text(
                            'Doctor Appointments',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...doctorBookings.map((AppointmentBooking booking) {
                            final Doctor? doc = _findDoctor(booking.doctorId);
                            final bool completed = _isCompletedStatus(
                              booking.status,
                            );
                            return _DoctorBookingCard(
                              booking: booking,
                              speciality: doc?.speciality ?? 'Specialist',
                              dateText: _formatDate(booking.date),
                              isUpcoming: _isUpcomingStatus(booking.status),
                              isCompleted: completed,
                              onViewDetails: () {
                                Navigator.of(context).push(
                                  FluidPageRoute<void>(
                                    builder: (BuildContext context) =>
                                        BookingConfirmationPage(
                                          booking: booking,
                                        ),
                                  ),
                                );
                              },
                              onViewPrescription: () =>
                                  _openPrescription(booking),
                              onDownloadPrescription: () =>
                                  _downloadPrescription(booking),
                              onSharePrescription: () =>
                                  _sharePrescription(booking),
                              onReschedule: () =>
                                  _rescheduleDoctorBooking(booking),
                              onCancel: () {
                                DoctorStore.instance.cancelBooking(
                                  booking.bookingId,
                                );
                              },
                            );
                          }),
                          const SizedBox(height: 16),
                        ],
                        if (showLabs && labBookings.isNotEmpty) ...<Widget>[
                          const Text(
                            'Lab Test Bookings',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...labBookings.map((LabBooking booking) {
                            final LabTest? test = _findLabTest(booking.testId);
                            final bool completed = _isCompletedStatus(
                              booking.status,
                            );
                            return _LabBookingCard(
                              booking: booking,
                              dateText: _formatDate(booking.date),
                              isUpcoming: _isUpcomingStatus(booking.status),
                              isCompleted: completed,
                              onViewDetails: () {
                                if (test != null) {
                                  Navigator.of(context).push(
                                    FluidPageRoute<void>(
                                      builder: (BuildContext context) =>
                                          LabTestDetailPage(test: test),
                                    ),
                                  );
                                }
                              },
                              onViewReport: () => _openLabReport(booking),
                              onDownloadReport: () =>
                                  _downloadLabReport(booking),
                              onShareReport: () => _shareLabReport(booking),
                              onCancel: () {
                                LabStore.instance.cancelLabBooking(
                                  booking.bookingId,
                                );
                              },
                            );
                          }),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorBookingCard extends StatelessWidget {
  const _DoctorBookingCard({
    required this.booking,
    required this.speciality,
    required this.dateText,
    required this.isUpcoming,
    required this.isCompleted,
    required this.onViewDetails,
    required this.onViewPrescription,
    required this.onDownloadPrescription,
    required this.onSharePrescription,
    required this.onReschedule,
    required this.onCancel,
  });

  final AppointmentBooking booking;
  final String speciality;
  final String dateText;
  final bool isUpcoming;
  final bool isCompleted;
  final VoidCallback onViewDetails;
  final VoidCallback onViewPrescription;
  final VoidCallback onDownloadPrescription;
  final VoidCallback onSharePrescription;
  final VoidCallback onReschedule;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = booking.doctorName
        .replaceFirst(RegExp(r'^Dr\.?\s*', caseSensitive: false), '')
        .trim()
        .split(RegExp(r'\s+'));
    final String initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (parts.isNotEmpty && parts.first.isNotEmpty
              ? parts.first[0].toUpperCase()
              : 'DR');
    final bool isCancelled = booking.status.toLowerCase().contains('cancelled');
    final Color statusBg = isCompleted
        ? const Color(0xFFECFDF5)
        : (isCancelled ? const Color(0xFFFEF2F2) : AppColors.lightMint);
    final Color statusFg = isCompleted
        ? AppColors.successGreen
        : (isCancelled ? const Color(0xFFDC2626) : AppColors.primaryEmerald);

    return GestureDetector(
      onTap: isCompleted ? onViewPrescription : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 23,
                  backgroundColor: AppColors.primaryEmerald,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        booking.doctorName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                      Text(
                        '$speciality • ${booking.consultationType}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    booking.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '$dateText • ${booking.timeSlot}  |  ID: ${booking.bookingId}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                if (isCompleted) ...<Widget>[
                  FilledButton.icon(
                    onPressed: onViewPrescription,
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('View Rx'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryEmerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onDownloadPrescription,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text('Download'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryEmerald,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onSharePrescription,
                    icon: const Icon(Icons.share_rounded, size: 16),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkText,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ] else ...<Widget>[
                  OutlinedButton(
                    onPressed: onViewDetails,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryEmerald,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: const Text('View Details'),
                  ),
                  if (isUpcoming) ...<Widget>[
                    OutlinedButton(
                      onPressed: onReschedule,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkText,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text('Reschedule'),
                    ),
                    TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LabBookingCard extends StatelessWidget {
  const _LabBookingCard({
    required this.booking,
    required this.dateText,
    required this.isUpcoming,
    required this.isCompleted,
    required this.onViewDetails,
    required this.onViewReport,
    required this.onDownloadReport,
    required this.onShareReport,
    required this.onCancel,
  });

  final LabBooking booking;
  final String dateText;
  final bool isUpcoming;
  final bool isCompleted;
  final VoidCallback onViewDetails;
  final VoidCallback onViewReport;
  final VoidCallback onDownloadReport;
  final VoidCallback onShareReport;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final bool isCancelled = booking.status.toLowerCase().contains('cancelled');
    final Color statusBg = isCompleted
        ? const Color(0xFFECFDF5)
        : (isCancelled ? const Color(0xFFFEF2F2) : AppColors.lightMint);
    final Color statusFg = isCompleted
        ? AppColors.successGreen
        : (isCancelled ? const Color(0xFFDC2626) : AppColors.primaryEmerald);

    return GestureDetector(
      onTap: isCompleted ? onViewReport : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.biotech_rounded,
                    color: AppColors.primaryEmerald,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        booking.testName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                      Text(
                        '${booking.labName} • ₹${booking.price}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    booking.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '$dateText • ${booking.timeSlot}  |  ID: ${booking.bookingId}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                if (isCompleted) ...<Widget>[
                  FilledButton.icon(
                    onPressed: onViewReport,
                    icon: const Icon(Icons.assignment_outlined, size: 16),
                    label: const Text('View Report'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.successGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onDownloadReport,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text('Download'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryEmerald,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onShareReport,
                    icon: const Icon(Icons.share_rounded, size: 16),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkText,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ] else ...<Widget>[
                  OutlinedButton(
                    onPressed: onViewDetails,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryEmerald,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: const Text('View Details'),
                  ),
                  if (isUpcoming)
                    TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                      ),
                      child: const Text('Cancel'),
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
