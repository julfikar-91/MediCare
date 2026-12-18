import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/lab_repository.dart';
import 'package:dr_pro/models/lab_test_models.dart';
import 'package:dr_pro/services/location_and_dialer_service.dart';
import 'package:dr_pro/theme/app_colors.dart';
import 'package:dr_pro/widgets/fluid_motion.dart';

/// Lab Test detail view with preparation notes, included parameters,
/// collection mode/date/slot selection, and instant profile-based booking.
class LabTestDetailPage extends StatefulWidget {
  const LabTestDetailPage({super.key, required this.test});

  final LabTest test;

  @override
  State<LabTestDetailPage> createState() => _LabTestDetailPageState();
}

class _LabTestDetailPageState extends State<LabTestDetailPage> {
  late String _collectionType;
  int _selectedDayIndex = 0;
  String _selectedSlot = LabStore.defaultTimeSlots.first;
  late final List<DateTime> _upcomingDays;

  @override
  void initState() {
    super.initState();
    _collectionType = widget.test.homeCollectionAvailable
        ? 'Home Sample Pickup'
        : 'Visit Lab';
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    _upcomingDays = List<DateTime>.generate(
      5,
      (int i) => today.add(Duration(days: i)),
    );
    LabStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    LabStore.instance.removeListener(_onStoreChanged);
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

  Future<void> _callLab() async {
    final bool launched = await LocationAndDialerService.launchDialer(
      widget.test.phoneNumber,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not open device dialer for ${widget.test.phoneNumber}.',
            ),
            backgroundColor: AppColors.darkText,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _bookTest() {
    if (LabStore.instance.isLabTestBooked(widget.test.id)) {
      final LabBooking existing = LabStore.instance.labBookings.firstWhere(
        (LabBooking b) => b.testId == widget.test.id,
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Already booked (${existing.bookingId}) • ${existing.collectionType} at ${existing.timeSlot}',
            ),
            backgroundColor: AppColors.primaryEmerald,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    HapticFeedback.mediumImpact();
    final LabBooking booking = LabStore.instance.quickBookLabTest(
      widget.test,
      collectionType: _collectionType,
      date: _upcomingDays[_selectedDayIndex],
      timeSlot: _selectedSlot,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Booked ${widget.test.name} (${booking.bookingId}) • $_collectionType',
          ),
          backgroundColor: AppColors.primaryEmerald,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final LabTest test = widget.test;
    final bool isBooked = LabStore.instance.isLabTestBooked(test.id);

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        backgroundColor: AppColors.creamBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.darkText,
          ),
        ),
        title: const Text(
          'Test Details',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: _callLab,
            tooltip: 'Call Lab',
            icon: const Icon(
              Icons.call_rounded,
              color: AppColors.primaryEmerald,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.lightGreenGradient,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            test.category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryEmerald,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${test.includedTestsCount} Parameters',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      test.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${test.labName} • ${test.city}, ${test.district}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Text(
                          '₹${test.price}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryEmerald,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '₹${test.originalPrice}',
                          style: const TextStyle(
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Reports in ${test.reportTime}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Preparation & Sample',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${test.sampleType} Sample • ${test.fastingInfo}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryEmerald,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      test.preparationNote,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Included Parameters',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: test.parameters.map((String param) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      param,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const Text(
                'Collection Mode',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children:
                    <String>[
                      if (test.homeCollectionAvailable) 'Home Sample Pickup',
                      'Visit Lab',
                    ].map((String mode) {
                      final bool selected = _collectionType == mode;
                      return ChoiceChip(
                        label: Text(mode),
                        selected: selected,
                        selectedColor: AppColors.lightMint,
                        backgroundColor: AppColors.cardBackground,
                        side: BorderSide(
                          color: selected
                              ? AppColors.primaryEmerald
                              : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.primaryEmerald
                              : AppColors.darkText,
                        ),
                        onSelected: (_) =>
                            setState(() => _collectionType = mode),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 18),
              const Text(
                'Select Date & Slot',
                style: TextStyle(
                  fontSize: 15.5,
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
                        onTap: () => setState(() => _selectedDayIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primaryEmerald
                                : AppColors.cardBackground,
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
                children: LabStore.defaultTimeSlots.map((String slot) {
                  final bool selected = slot == _selectedSlot;
                  return ChoiceChip(
                    label: Text(slot),
                    selected: selected,
                    selectedColor: AppColors.lightMint,
                    backgroundColor: AppColors.cardBackground,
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
                    onSelected: (_) => setState(() => _selectedSlot = slot),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FrostedGlassSurface(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: SafeArea(
            top: false,
            child: FluidTap(
              onTap: _bookTest,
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
                      isBooked ? 'Booked ✓' : 'Book Test • ₹${test.price}',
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
