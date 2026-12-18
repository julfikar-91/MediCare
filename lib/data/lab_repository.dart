import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/data/doctor_repository.dart';
import 'package:dr_pro/models/lab_test_models.dart';
import 'package:dr_pro/models/medical_records.dart';

/// Repository and local store for West Bengal diagnostic lab tests and bookings.
class LabStore extends ChangeNotifier {
  LabStore._internal() {
    _seedInitialLabBookings();
  }

  static final LabStore instance = LabStore._internal();

  static const List<String> categories = <String>[
    'All',
    'Popular Packages',
    'Blood & CBC',
    'Diabetes',
    'Thyroid',
    'Heart & Lipid',
    'Vitamins',
  ];

  static const List<String> defaultTimeSlots = <String>[
    '07:30 AM',
    '09:00 AM',
    '10:30 AM',
    '04:30 PM',
    '06:00 PM',
  ];

  static const List<LabTest> demoLabTests = <LabTest>[
    LabTest(
      id: 'lab_1',
      name: 'Complete Blood Count (CBC)',
      category: 'Blood & CBC',
      sampleType: 'Blood',
      fastingRequired: false,
      fastingInfo: 'No Fasting Required',
      reportTime: '6 hrs',
      labName: 'NIRMANAKAYA Diagnostics Barasat',
      city: 'Barasat',
      district: 'North 24 Parganas',
      phoneNumber: '+91 98300 44551',
      price: 350,
      originalPrice: 500,
      includedTestsCount: 24,
      parameters: <String>[
        'Hemoglobin (Hb)',
        'RBC Count',
        'Total WBC Count',
        'Platelet Count',
        'PCV / Hematocrit',
        'MCV, MCH, MCHC',
      ],
      homeCollectionAvailable: true,
      preparationNote:
          'No fasting needed. Drink plenty of water before sample collection.',
    ),
    LabTest(
      id: 'lab_2',
      name: 'Full Body Wellness Checkup',
      category: 'Popular Packages',
      sampleType: 'Blood & Urine',
      fastingRequired: true,
      fastingInfo: 'Fasting 8–10 hrs',
      reportTime: '12 hrs',
      labName: 'Apollo Diagnostics Salt Lake',
      city: 'Salt Lake',
      district: 'Kolkata',
      phoneNumber: '+91 98311 55662',
      price: 1299,
      originalPrice: 2200,
      includedTestsCount: 68,
      parameters: <String>[
        'CBC (24 Parameters)',
        'Liver Function Test (LFT)',
        'Kidney Function Test (KFT)',
        'Lipid Profile',
        'Thyroid Profile (T3, T4, TSH)',
        'Fasting Blood Sugar & HbA1c',
      ],
      homeCollectionAvailable: true,
      preparationNote:
          'Overnight fasting of 8–10 hours required. Plain water is allowed.',
    ),
    LabTest(
      id: 'lab_3',
      name: 'HbA1c & Diabetes Care Panel',
      category: 'Diabetes',
      sampleType: 'Blood',
      fastingRequired: true,
      fastingInfo: 'Fasting 8 hrs',
      reportTime: '8 hrs',
      labName: 'Suraksha Lab Madhyamgram',
      city: 'Madhyamgram',
      district: 'North 24 Parganas',
      phoneNumber: '+91 98302 66773',
      price: 499,
      originalPrice: 750,
      includedTestsCount: 6,
      parameters: <String>[
        'HbA1c (Glycated Hemoglobin)',
        'Estimated Average Glucose',
        'Fasting Blood Glucose',
        'Urine Microalbumin',
      ],
      homeCollectionAvailable: true,
      preparationNote:
          'Fast for 8 hours before morning blood sample collection.',
    ),
    LabTest(
      id: 'lab_4',
      name: 'Thyroid Profile (T3, T4, TSH)',
      category: 'Thyroid',
      sampleType: 'Blood',
      fastingRequired: false,
      fastingInfo: 'No Fasting Required',
      reportTime: '8 hrs',
      labName: 'Howrah Central Diagnostics',
      city: 'Shibpur',
      district: 'Howrah',
      phoneNumber: '+91 98304 77884',
      price: 450,
      originalPrice: 650,
      includedTestsCount: 3,
      parameters: <String>[
        'Triiodothyronine (T3)',
        'Thyroxine (T4)',
        'Thyroid Stimulating Hormone (TSH)',
      ],
      homeCollectionAvailable: true,
      preparationNote:
          'Take sample before thyroid medication if advised by your physician.',
    ),
    LabTest(
      id: 'lab_5',
      name: 'Lipid & Heart Health Profile',
      category: 'Heart & Lipid',
      sampleType: 'Blood',
      fastingRequired: true,
      fastingInfo: 'Fasting 10–12 hrs',
      reportTime: '10 hrs',
      labName: 'Park Street Heart & Lab',
      city: 'Park Street',
      district: 'Kolkata',
      phoneNumber: '+91 98303 88995',
      price: 650,
      originalPrice: 950,
      includedTestsCount: 8,
      parameters: <String>[
        'Total Cholesterol',
        'HDL Cholesterol',
        'LDL Cholesterol',
        'Triglycerides',
        'VLDL & Cholesterol Ratio',
      ],
      homeCollectionAvailable: true,
      preparationNote: '10–12 hours fasting is recommended for accurate triglyceride levels.',
    ),
    LabTest(
      id: 'lab_6',
      name: 'Vitamin D (25-OH) & B12 Combo',
      category: 'Vitamins',
      sampleType: 'Blood',
      fastingRequired: false,
      fastingInfo: 'No Fasting Required',
      reportTime: '12 hrs',
      labName: 'Chinsurah MedLab & Scan',
      city: 'Chinsurah',
      district: 'Hooghly',
      phoneNumber: '+91 98305 99006',
      price: 899,
      originalPrice: 1450,
      includedTestsCount: 2,
      parameters: <String>[
        'Vitamin D Total (25-Hydroxy)',
        'Vitamin B12 (Cyanocobalamin)',
      ],
      homeCollectionAvailable: true,
      preparationNote:
          'No special fasting needed. Can be collected anytime during the day.',
    ),
    LabTest(
      id: 'lab_7',
      name: 'Liver & Kidney Function Package',
      category: 'Popular Packages',
      sampleType: 'Blood',
      fastingRequired: true,
      fastingInfo: 'Fasting 8 hrs',
      reportTime: '10 hrs',
      labName: 'Baruipur Diagnostic Hub',
      city: 'Baruipur',
      district: 'South 24 Parganas',
      phoneNumber: '+91 98306 11220',
      price: 799,
      originalPrice: 1200,
      includedTestsCount: 22,
      parameters: <String>[
        'SGOT / AST & SGPT / ALT',
        'Total & Direct Bilirubin',
        'Serum Creatinine & Urea',
        'Uric Acid & Electrolytes',
      ],
      homeCollectionAvailable: true,
      preparationNote:
          '8 hours fasting recommended; avoid heavy meals the night before.',
    ),
  ];

  final List<LabBooking> _labBookings = <LabBooking>[];

  List<LabBooking> get labBookings =>
      List<LabBooking>.unmodifiable(_labBookings);

  bool isLabTestBooked(String testId) {
    return _labBookings.any((LabBooking b) {
      final String s = b.status.toLowerCase();
      return b.testId == testId &&
          !s.contains('completed') &&
          !s.contains('cancelled');
    });
  }

  /// Books a lab test immediately using the user's saved profile.
  LabBooking quickBookLabTest(
    LabTest test, {
    String? collectionType,
    DateTime? date,
    String? timeSlot,
  }) {
    final UserProfile profile = DoctorStore.instance.userProfile;
    final DateTime now = DateTime.now();
    final DateTime chosenDate = date ?? DateTime(now.year, now.month, now.day);
    final String suffix = (now.millisecondsSinceEpoch % 9000 + 1000).toString();
    final LabBooking booking = LabBooking(
      bookingId: 'LAB-${now.year}-$suffix',
      testId: test.id,
      testName: test.name,
      labName: test.labName,
      labPhone: test.phoneNumber,
      patientName: profile.name,
      age: profile.age,
      gender: profile.gender,
      mobile: profile.phone.isEmpty ? '+91 98300 11223' : profile.phone,
      collectionType:
          collectionType ??
          (test.homeCollectionAvailable ? 'Home Sample Pickup' : 'Visit Lab'),
      date: chosenDate,
      timeSlot: timeSlot ?? defaultTimeSlots.first,
      price: test.price,
      status: 'Booked',
    );
    _labBookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  void markLabBookingCompleted(String bookingId) {
    final int index = _labBookings.indexWhere(
      (LabBooking b) => b.bookingId == bookingId,
    );
    if (index != -1) {
      _labBookings[index] = _labBookings[index].copyWith(status: 'Completed');
      notifyListeners();
    }
  }

  void cancelLabBooking(String bookingId) {
    final int index = _labBookings.indexWhere(
      (LabBooking b) => b.bookingId == bookingId,
    );
    if (index != -1) {
      _labBookings[index] = _labBookings[index].copyWith(status: 'Cancelled');
      notifyListeners();
    }
  }

  void _seedInitialLabBookings() {
    final DateTime now = DateTime.now();
    final UserProfile profile = DoctorStore.instance.userProfile;
    _labBookings.addAll(<LabBooking>[
      LabBooking(
        bookingId: 'LAB-2026-7412',
        testId: demoLabTests[1].id,
        testName: demoLabTests[1].name,
        labName: demoLabTests[1].labName,
        labPhone: demoLabTests[1].phoneNumber,
        patientName: profile.name,
        age: profile.age,
        gender: profile.gender,
        mobile: profile.phone,
        collectionType: 'Home Sample Pickup',
        date: DateTime(now.year, now.month, now.day + 1),
        timeSlot: '07:30 AM',
        price: demoLabTests[1].price,
        status: 'Confirmed',
      ),
      LabBooking(
        bookingId: 'LAB-2026-6820',
        testId: demoLabTests[0].id,
        testName: demoLabTests[0].name,
        labName: demoLabTests[0].labName,
        labPhone: demoLabTests[0].phoneNumber,
        patientName: profile.name,
        age: profile.age,
        gender: profile.gender,
        mobile: profile.phone,
        collectionType: 'Home Sample Pickup',
        date: DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 5)),
        timeSlot: '08:00 AM',
        price: demoLabTests[0].price,
        status: 'Completed',
      ),
      LabBooking(
        bookingId: 'LAB-2026-6104',
        testId: demoLabTests[4].id,
        testName: demoLabTests[4].name,
        labName: demoLabTests[4].labName,
        labPhone: demoLabTests[4].phoneNumber,
        patientName: profile.name,
        age: profile.age,
        gender: profile.gender,
        mobile: profile.phone,
        collectionType: 'Home Sample Pickup',
        date: DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 12)),
        timeSlot: '07:30 AM',
        price: demoLabTests[4].price,
        status: 'Completed',
      ),
    ]);
  }

  /// Returns a complete NABL diagnostic report for any completed lab booking.
  LabDiagnosticReport reportForBooking(LabBooking booking) {
    final LabTest test = demoLabTests.firstWhere(
      (LabTest t) => t.id == booking.testId,
      orElse: () => demoLabTests.first,
    );
    final String dateText =
        '${booking.date.day.toString().padLeft(2, '0')}-${booking.date.month.toString().padLeft(2, '0')}-${booking.date.year}';
    final String reportId = booking.bookingId.replaceFirst('LAB', 'RPT');

    if (booking.testId == 'lab_1') {
      return LabDiagnosticReport(
        reportId: reportId,
        bookingId: booking.bookingId,
        testName: booking.testName,
        labName: booking.labName,
        labAddress: '${test.city}, ${test.district}, West Bengal',
        labPhone: booking.labPhone,
        nablNumber: 'NABL MC-4109',
        patientName: booking.patientName,
        patientAge: booking.age,
        patientGender: booking.gender,
        referredBy: 'Dr. Anirban Chatterjee',
        sampleType: 'EDTA Whole Blood',
        collectedOn: '$dateText • ${booking.timeSlot}',
        reportedOn: '$dateText • 02:15 PM',
        results: const <LabParameterResult>[
          LabParameterResult(
            parameter: 'Hemoglobin (Hb)',
            observedValue: '14.2',
            unit: 'g/dL',
            referenceRange: '13.0 – 17.0',
          ),
          LabParameterResult(
            parameter: 'RBC Count',
            observedValue: '4.92',
            unit: 'mill/µL',
            referenceRange: '4.5 – 5.9',
          ),
          LabParameterResult(
            parameter: 'Total WBC Count',
            observedValue: '7,200',
            unit: '/cumm',
            referenceRange: '4,000 – 11,000',
          ),
          LabParameterResult(
            parameter: 'Platelet Count',
            observedValue: '2.45',
            unit: 'lakh/cumm',
            referenceRange: '1.50 – 4.50',
          ),
          LabParameterResult(
            parameter: 'PCV / Hematocrit',
            observedValue: '42.6',
            unit: '%',
            referenceRange: '40.0 – 50.0',
          ),
          LabParameterResult(
            parameter: 'MCV (Mean Corpuscular Vol.)',
            observedValue: '86.6',
            unit: 'fL',
            referenceRange: '80.0 – 100.0',
          ),
        ],
        clinicalRemarks: 'Normocytic normochromic RBC picture. Leukocyte and platelet counts are within normal biological reference limits.',
        pathologistName: 'Dr. Indrajit Roy',
        pathologistQualification: 'MBBS, MD (Pathology)',
      );
    }

    if (booking.testId == 'lab_5') {
      return LabDiagnosticReport(
        reportId: reportId,
        bookingId: booking.bookingId,
        testName: booking.testName,
        labName: booking.labName,
        labAddress: '${test.city}, ${test.district}, West Bengal',
        labPhone: booking.labPhone,
        nablNumber: 'NABL MC-3824',
        patientName: booking.patientName,
        patientAge: booking.age,
        patientGender: booking.gender,
        referredBy: 'Dr. Subhajit Sen',
        sampleType: 'Fasting Serum (10 hrs)',
        collectedOn: '$dateText • ${booking.timeSlot}',
        reportedOn: '$dateText • 04:40 PM',
        results: const <LabParameterResult>[
          LabParameterResult(
            parameter: 'Total Cholesterol',
            observedValue: '192',
            unit: 'mg/dL',
            referenceRange: '< 200',
          ),
          LabParameterResult(
            parameter: 'HDL Cholesterol (Good)',
            observedValue: '48',
            unit: 'mg/dL',
            referenceRange: '> 40',
          ),
          LabParameterResult(
            parameter: 'LDL Cholesterol',
            observedValue: '118',
            unit: 'mg/dL',
            referenceRange: '< 100',
            statusFlag: 'Borderline',
          ),
          LabParameterResult(
            parameter: 'Triglycerides',
            observedValue: '132',
            unit: 'mg/dL',
            referenceRange: '< 150',
          ),
          LabParameterResult(
            parameter: 'VLDL Cholesterol',
            observedValue: '26.4',
            unit: 'mg/dL',
            referenceRange: '< 30',
          ),
        ],
        clinicalRemarks: 'Total cholesterol & triglycerides are normal. LDL cholesterol is borderline high; regular walking and low saturated fat diet advised.',
        pathologistName: 'Dr. Supriya Sen',
        pathologistQualification: 'MBBS, MD (Biochemistry)',
      );
    }

    return LabDiagnosticReport(
      reportId: reportId,
      bookingId: booking.bookingId,
      testName: booking.testName,
      labName: booking.labName,
      labAddress: '${test.city}, ${test.district}, West Bengal',
      labPhone: booking.labPhone,
      nablNumber: 'NABL MC-4109',
      patientName: booking.patientName,
      patientAge: booking.age,
      patientGender: booking.gender,
      referredBy: 'Self / Preventive Screening',
      sampleType: test.sampleType,
      collectedOn: '$dateText • ${booking.timeSlot}',
      reportedOn: '$dateText • 05:00 PM',
      results: test.parameters
          .map(
            (String p) => LabParameterResult(
              parameter: p,
              observedValue: 'Within Range',
              unit: '',
              referenceRange: 'Normal',
            ),
          )
          .toList(),
      clinicalRemarks: 'All evaluated parameters are within standard diagnostic intervals. Correlate clinically with your physician.',
      pathologistName: 'Dr. Indrajit Roy',
      pathologistQualification: 'MBBS, MD (Pathology)',
    );
  }
}
