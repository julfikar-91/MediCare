import 'package:material_ui/material_ui.dart';

import 'package:dr_pro/models/doctor_models.dart';
import 'package:dr_pro/models/medical_records.dart';

/// Stores the logged-in user's profile details for instant one-tap booking.
class UserProfile {
  const UserProfile({
    this.name = 'Julfikar',
    this.age = 26,
    this.gender = 'Male',
    this.phone = '+91 98300 11223',
    this.email = '',
    this.avatarId = '',
  });

  final String name;
  final int age;
  final String gender;
  final String phone;
  final String email;
  final String avatarId;

  UserProfile copyWith({
    String? name,
    int? age,
    String? gender,
    String? phone,
    String? email,
    String? avatarId,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarId: avatarId ?? this.avatarId,
    );
  }
}

/// Central demo repository and local store for West Bengal doctors,
/// bookings, and patient reviews.
class DoctorStore extends ChangeNotifier {
  DoctorStore._internal() {
    _seedInitialReviews();
    _seedInitialBookings();
  }

  static final DoctorStore instance = DoctorStore._internal();

  static const List<SpecialityCategory> specialities = <SpecialityCategory>[
    SpecialityCategory(
      name: 'General Physician',
      icon: Icons.medical_services_outlined,
    ),
    SpecialityCategory(
      name: 'Cardiologist',
      icon: Icons.favorite_outline_rounded,
    ),
    SpecialityCategory(
      name: 'Dermatologist',
      icon: Icons.face_retouching_natural_outlined,
    ),
    SpecialityCategory(name: 'Neurologist', icon: Icons.psychology_outlined),
    SpecialityCategory(
      name: 'Orthopedic',
      icon: Icons.accessibility_new_rounded,
    ),
    SpecialityCategory(name: 'Dentist', icon: Icons.health_and_safety_outlined),
    SpecialityCategory(name: 'Pediatrician', icon: Icons.child_care_rounded),
    SpecialityCategory(
      name: 'Gynecologist',
      icon: Icons.pregnant_woman_rounded,
    ),
    SpecialityCategory(name: 'ENT Specialist', icon: Icons.hearing_outlined),
    SpecialityCategory(
      name: 'Ophthalmologist',
      icon: Icons.visibility_outlined,
    ),
  ];

  static const List<LocationInfo> westBengalLocations = <LocationInfo>[
    LocationInfo(
      city: 'Barasat',
      district: 'North 24 Parganas',
      state: 'West Bengal',
      pinCode: '700124',
    ),
    LocationInfo(
      city: 'Salt Lake',
      district: 'Kolkata',
      state: 'West Bengal',
      pinCode: '700091',
    ),
    LocationInfo(
      city: 'Baruipur',
      district: 'South 24 Parganas',
      state: 'West Bengal',
      pinCode: '700144',
    ),
    LocationInfo(
      city: 'Shibpur',
      district: 'Howrah',
      state: 'West Bengal',
      pinCode: '711102',
    ),
    LocationInfo(
      city: 'Chinsurah',
      district: 'Hooghly',
      state: 'West Bengal',
      pinCode: '712101',
    ),
  ];

  static const List<Doctor> demoDoctors = <Doctor>[
    Doctor(
      id: 'doc_1',
      name: 'Dr. Anirban Chatterjee',
      speciality: 'General Physician',
      qualifications: 'MBBS, MD (General Medicine)',
      experienceYears: 14,
      hospitalName: 'Barasat Care Clinic & Hospital',
      city: 'Barasat',
      district: 'North 24 Parganas',
      state: 'West Bengal',
      pinCode: '700124',
      address:
          'Jessore Road, Colony More, Barasat, North 24 Parganas, WB 700124',
      phoneNumber: '+91 98300 11223',
      consultationFee: 500,
      rating: 4.8,
      reviewCount: 214,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 05:30 PM',
      supportsOnline: true,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
      timings: '10:00 AM – 01:30 PM, 05:00 PM – 08:30 PM',
      availableSlots: <String>[
        '10:30 AM',
        '11:30 AM',
        '05:30 PM',
        '06:15 PM',
        '07:00 PM',
      ],
      about: 'Senior General Physician specializing in fever management, diabetes, hypertension, and preventive adult healthcare in North 24 Parganas.',
      services: <String>[
        'Fever & Viral Care',
        'Diabetes & BP Management',
        'Thyroid Screening',
        'Preventive Health Checkup',
      ],
      avatarColor: Color(0xFF2B6EF2),
    ),
    Doctor(
      id: 'doc_2',
      name: 'Dr. Subhajit Sen',
      speciality: 'Cardiologist',
      qualifications: 'MBBS, MD, DM (Cardiology)',
      experienceYears: 18,
      hospitalName: 'Apollo Multispeciality Clinic',
      city: 'Salt Lake',
      district: 'Kolkata',
      state: 'West Bengal',
      pinCode: '700091',
      address: 'Sector V, Salt Lake, Kolkata, West Bengal 700091',
      phoneNumber: '+91 98311 22334',
      consultationFee: 1100,
      rating: 4.9,
      reviewCount: 342,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 06:00 PM',
      supportsOnline: true,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Wed', 'Fri', 'Sat'],
      timings: '11:00 AM – 02:00 PM, 06:00 PM – 08:00 PM',
      availableSlots: <String>['11:00 AM', '12:30 PM', '06:00 PM', '07:15 PM'],
      about: 'Consultant Interventional Cardiologist with 18+ years of clinical excellence in ECG evaluation, echocardiography, and heart failure care.',
      services: <String>[
        'ECG & Echo Review',
        'Hypertension Care',
        'Chest Pain Evaluation',
        'Lipid & Heart Risk Screening',
      ],
      avatarColor: Color(0xFF1D4ED8),
    ),
    Doctor(
      id: 'doc_3',
      name: 'Dr. Rituparna Dasgupta',
      speciality: 'Dermatologist',
      qualifications: 'MBBS, MD (Dermatology, Venereology)',
      experienceYears: 11,
      hospitalName: 'Madhyamgram Skin & Care Centre',
      city: 'Madhyamgram',
      district: 'North 24 Parganas',
      state: 'West Bengal',
      pinCode: '700129',
      address: 'Sodepur Road, Madhyamgram, North 24 Parganas, WB 700129',
      phoneNumber: '+91 98302 33445',
      consultationFee: 650,
      rating: 4.7,
      reviewCount: 178,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 04:45 PM',
      supportsOnline: true,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Tue', 'Thu', 'Sat'],
      timings: '04:00 PM – 08:00 PM',
      availableSlots: <String>['04:45 PM', '05:30 PM', '06:30 PM', '07:15 PM'],
      about: 'Clinical & aesthetic dermatologist treating eczema, acne, hair fall, fungal infections, and allergy-related skin conditions.',
      services: <String>[
        'Acne & Scar Care',
        'Skin Allergy & Eczema',
        'Hair Fall & Scalp Care',
        'Fungal Infection Treatment',
      ],
      avatarColor: Color(0xFF2B6EF2),
    ),
    Doctor(
      id: 'doc_4',
      name: 'Dr. Soumyadeep Banerjee',
      speciality: 'Neurologist',
      qualifications: 'MBBS, MD, DM (Neurology)',
      experienceYears: 16,
      hospitalName: 'Park Street Neuro Institute',
      city: 'Park Street',
      district: 'Kolkata',
      state: 'West Bengal',
      pinCode: '700016',
      address: '42 Park Street, Kolkata, West Bengal 700016',
      phoneNumber: '+91 98303 44556',
      consultationFee: 1200,
      rating: 4.9,
      reviewCount: 289,
      isAvailableToday: false,
      nextAvailableSlot: 'Tomorrow, 11:00 AM',
      supportsOnline: true,
      supportsInClinic: true,
      availableDays: <String>['Tue', 'Thu', 'Sat'],
      timings: '11:00 AM – 03:00 PM',
      availableSlots: <String>['11:00 AM', '12:00 PM', '01:30 PM', '02:15 PM'],
      about: 'Consultant Neurologist specializing in migraine, epilepsy, stroke recovery, and peripheral neuropathy.',
      services: <String>[
        'Migraine & Headache Clinic',
        'Stroke Rehabilitation',
        'Epilepsy Management',
        'Nerve & Spine Care',
      ],
      avatarColor: Color(0xFF1E40AF),
    ),
    Doctor(
      id: 'doc_5',
      name: 'Dr. Debashish Roy',
      speciality: 'Orthopedic',
      qualifications: 'MBBS, MS (Orthopedics)',
      experienceYears: 15,
      hospitalName: 'Howrah Bone & Joint Hospital',
      city: 'Shibpur',
      district: 'Howrah',
      state: 'West Bengal',
      pinCode: '711102',
      address: 'GT Road South, Shibpur, Howrah, West Bengal 711102',
      phoneNumber: '+91 98304 55667',
      consultationFee: 700,
      rating: 4.6,
      reviewCount: 164,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 06:30 PM',
      supportsOnline: false,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Wed', 'Thu', 'Fri', 'Sat'],
      timings: '10:30 AM – 01:00 PM, 06:00 PM – 08:30 PM',
      availableSlots: <String>['10:30 AM', '12:00 PM', '06:30 PM', '07:30 PM'],
      about: 'Orthopedic & joint replacement surgeon focused on knee pain, sports injuries, arthritis, and fracture rehabilitation.',
      services: <String>[
        'Knee & Joint Pain',
        'Sports Injury Care',
        'Back & Neck Pain',
        'Fracture Follow-up',
      ],
      avatarColor: Color(0xFF2B6EF2),
    ),
    Doctor(
      id: 'doc_6',
      name: 'Dr. Moumita Ghosh',
      speciality: 'Dentist',
      qualifications: 'BDS, MDS (Conservative Dentistry)',
      experienceYears: 9,
      hospitalName: 'Chinsurah Smile Dental Studio',
      city: 'Chinsurah',
      district: 'Hooghly',
      state: 'West Bengal',
      pinCode: '712101',
      address: 'Khadina More, Chinsurah, Hooghly, West Bengal 712101',
      phoneNumber: '+91 98305 66778',
      consultationFee: 400,
      rating: 4.8,
      reviewCount: 132,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 05:00 PM',
      supportsOnline: false,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Tue', 'Wed', 'Fri', 'Sat'],
      timings: '10:00 AM – 01:30 PM, 04:30 PM – 08:00 PM',
      availableSlots: <String>['10:30 AM', '12:15 PM', '05:00 PM', '06:30 PM'],
      about: 'Painless root canal specialist and cosmetic dentist providing gentle dental care for families in Hooghly.',
      services: <String>[
        'Root Canal Treatment',
        'Scaling & Polishing',
        'Tooth Extraction',
        'Dental Crowns & Fillings',
      ],
      avatarColor: Color(0xFF1D4ED8),
    ),
    Doctor(
      id: 'doc_7',
      name: 'Dr. Pradip Kumar Mondal',
      speciality: 'Pediatrician',
      qualifications: 'MBBS, MD (Pediatrics)',
      experienceYears: 13,
      hospitalName: 'Baruipur Child Care Clinic',
      city: 'Baruipur',
      district: 'South 24 Parganas',
      state: 'West Bengal',
      pinCode: '700144',
      address: 'Kulpi Road, Baruipur, South 24 Parganas, WB 700144',
      phoneNumber: '+91 98306 77889',
      consultationFee: 550,
      rating: 4.8,
      reviewCount: 196,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 05:15 PM',
      supportsOnline: true,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Tue', 'Wed', 'Thu', 'Sat', 'Sun'],
      timings: '09:30 AM – 12:30 PM, 05:00 PM – 08:00 PM',
      availableSlots: <String>['10:00 AM', '11:30 AM', '05:15 PM', '06:45 PM'],
      about: 'Pediatrician & neonatologist dedicated to child immunization, growth monitoring, nutrition, and pediatric respiratory care.',
      services: <String>[
        'Child Vaccination',
        'Newborn & Infant Care',
        'Pediatric Fever & Cough',
        'Nutrition & Growth Check',
      ],
      avatarColor: Color(0xFF2B6EF2),
    ),
    Doctor(
      id: 'doc_8',
      name: 'Dr. Sreeparna Mukherjee',
      speciality: 'Gynecologist',
      qualifications: 'MBBS, MS (Obstetrics & Gynecology)',
      experienceYears: 12,
      hospitalName: 'Dum Dum Women Wellness Clinic',
      city: 'Dum Dum',
      district: 'North 24 Parganas',
      state: 'West Bengal',
      pinCode: '700074',
      address: 'Nagerbazar, Dum Dum, North 24 Parganas, WB 700074',
      phoneNumber: '+91 98307 88990',
      consultationFee: 750,
      rating: 4.9,
      reviewCount: 251,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 06:15 PM',
      supportsOnline: true,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Wed', 'Thu', 'Sat'],
      timings: '11:00 AM – 01:30 PM, 05:30 PM – 08:00 PM',
      availableSlots: <String>['11:15 AM', '12:30 PM', '06:15 PM', '07:15 PM'],
      about: 'Experienced Gynecologist & Obstetrician offering compassionate antenatal care, PCOS management, and women preventive screenings.',
      services: <String>[
        'Antenatal & Pregnancy Care',
        'PCOS / Hormonal Balance',
        'Women Wellness Screening',
        'Fertility Counseling',
      ],
      avatarColor: Color(0xFF1E40AF),
    ),
    Doctor(
      id: 'doc_9',
      name: 'Dr. Arindam Bose',
      speciality: 'ENT Specialist',
      qualifications: 'MBBS, MS (ENT)',
      experienceYears: 10,
      hospitalName: 'Serampore ENT & Head Clinic',
      city: 'Serampore',
      district: 'Hooghly',
      state: 'West Bengal',
      pinCode: '712201',
      address: 'GT Road, Serampore, Hooghly, West Bengal 712201',
      phoneNumber: '+91 98308 99001',
      consultationFee: 500,
      rating: 4.6,
      reviewCount: 118,
      isAvailableToday: false,
      nextAvailableSlot: 'Tomorrow, 10:30 AM',
      supportsOnline: true,
      supportsInClinic: true,
      availableDays: <String>['Tue', 'Wed', 'Fri', 'Sat'],
      timings: '10:30 AM – 01:30 PM, 05:00 PM – 07:30 PM',
      availableSlots: <String>['10:30 AM', '11:45 AM', '05:30 PM', '06:45 PM'],
      about: 'ENT surgeon managing sinusitis, ear infections, vertigo, throat disorders, and hearing evaluations.',
      services: <String>[
        'Sinus & Nasal Allergy',
        'Ear Pain & Wax Removal',
        'Vertigo & Balance Care',
        'Throat & Voice Care',
      ],
      avatarColor: Color(0xFF1D4ED8),
    ),
    Doctor(
      id: 'doc_10',
      name: 'Dr. Tapasya Mitra',
      speciality: 'Ophthalmologist',
      qualifications: 'MBBS, MS (Ophthalmology)',
      experienceYears: 11,
      hospitalName: 'Behala Netralaya Eye Centre',
      city: 'Behala',
      district: 'South 24 Parganas',
      state: 'West Bengal',
      pinCode: '700034',
      address: 'Diamond Harbour Road, Behala, South 24 Parganas, WB 700034',
      phoneNumber: '+91 98309 10112',
      consultationFee: 600,
      rating: 4.8,
      reviewCount: 185,
      isAvailableToday: true,
      nextAvailableSlot: 'Today, 04:30 PM',
      supportsOnline: false,
      supportsInClinic: true,
      availableDays: <String>['Mon', 'Tue', 'Thu', 'Fri', 'Sat'],
      timings: '10:00 AM – 01:00 PM, 04:00 PM – 07:30 PM',
      availableSlots: <String>['10:15 AM', '11:45 AM', '04:30 PM', '06:00 PM'],
      about: 'Eye specialist & cataract surgeon providing comprehensive vision testing, dry-eye treatment, and diabetic retinopathy screening.',
      services: <String>[
        'Complete Eye Checkup',
        'Cataract Evaluation',
        'Dry Eye & Computer Strain',
        'Diabetic Eye Screening',
      ],
      avatarColor: Color(0xFF2B6EF2),
    ),
  ];

  final List<AppointmentBooking> _bookings = <AppointmentBooking>[];
  final Set<String> _seededBookingIds = <String>{};
  final Map<String, List<DoctorReview>> _reviewsByDoctor =
      <String, List<DoctorReview>>{};
  UserProfile _userProfile = const UserProfile();

  UserProfile get userProfile => _userProfile;

  void updateUserProfile(UserProfile profile) {
    _userProfile = profile;
    notifyListeners();
  }

  bool isDoctorBooked(String doctorId) {
    return _bookings.any((AppointmentBooking b) {
      final String s = b.status.toLowerCase();
      return b.doctorId == doctorId &&
          !s.contains('completed') &&
          !s.contains('cancelled');
    });
  }

  /// Books an appointment immediately using the saved user profile without
  /// opening a separate booking form.
  AppointmentBooking quickBookFromProfile(
    Doctor doctor, {
    DateTime? date,
    String? timeSlot,
    String? consultationType,
  }) {
    final DateTime now = DateTime.now();
    final DateTime chosenDate = date ?? DateTime(now.year, now.month, now.day);
    final String suffix = (now.millisecondsSinceEpoch % 9000 + 1000).toString();
    final AppointmentBooking booking = AppointmentBooking(
      bookingId: 'DRP-${now.year}-$suffix',
      doctorId: doctor.id,
      doctorName: doctor.name,
      doctorPhone: doctor.phoneNumber,
      hospitalName: doctor.hospitalName,
      patientName: _userProfile.name,
      age: _userProfile.age,
      gender: _userProfile.gender,
      mobile: _userProfile.phone.isEmpty
          ? '+91 98300 11223'
          : _userProfile.phone,
      email: _userProfile.email,
      date: chosenDate,
      timeSlot: timeSlot ?? doctor.availableSlots.first,
      consultationType:
          consultationType ??
          (doctor.supportsInClinic ? 'In-Clinic' : 'Online'),
      symptoms: 'Consultation requested from profile',
      notes: '',
      consultationFee: doctor.consultationFee,
      status: 'Booked',
    );
    _bookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  List<AppointmentBooking> get bookings =>
      List<AppointmentBooking>.unmodifiable(_bookings);

  /// Returns the latest active appointment explicitly booked by the user
  /// so the Home dashboard retains its default showcase card until a new booking occurs.
  AppointmentBooking? get latestUserBooking {
    for (final AppointmentBooking b in _bookings) {
      if (!_seededBookingIds.contains(b.bookingId) &&
          !b.status.toLowerCase().contains('cancelled')) {
        return b;
      }
    }
    return null;
  }

  void _seedInitialReviews() {
    for (final Doctor doc in demoDoctors) {
      _reviewsByDoctor[doc.id] = <DoctorReview>[
        DoctorReview(
          id: '${doc.id}_rev_1',
          doctorId: doc.id,
          patientName: 'Sayanika M.',
          rating: 5,
          dateLabel: 'Verified Visit • 12 Nov 2026',
          feedback: 'Very patient listener and explained every medicine clearly. Smooth clinic experience.',
        ),
        DoctorReview(
          id: '${doc.id}_rev_2',
          doctorId: doc.id,
          patientName: 'Debanjan K.',
          rating: doc.rating >= 4.8 ? 5 : 4,
          dateLabel: 'Verified Visit • 04 Nov 2026',
          feedback:
              'Helpful diagnosis and minimal waiting time at ${doc.hospitalName}.',
        ),
      ];
    }
  }

  List<DoctorReview> reviewsForDoctor(String doctorId) {
    return List<DoctorReview>.unmodifiable(
      _reviewsByDoctor[doctorId] ?? const <DoctorReview>[],
    );
  }

  double averageRatingForDoctor(Doctor doctor) {
    final List<DoctorReview> list =
        _reviewsByDoctor[doctor.id] ?? <DoctorReview>[];
    if (list.isEmpty) {
      return doctor.rating;
    }
    // Combine base demo rating weight with newly submitted reviews
    final int extraCount = list.length - 2;
    if (extraCount <= 0) {
      return doctor.rating;
    }
    final double extraSum = list
        .skip(2)
        .fold<double>(0, (double sum, DoctorReview r) => sum + r.rating);
    final double combined =
        ((doctor.rating * doctor.reviewCount) + extraSum) /
        (doctor.reviewCount + extraCount);
    return double.parse(combined.toStringAsFixed(1));
  }

  int reviewCountForDoctor(Doctor doctor) {
    final List<DoctorReview> list =
        _reviewsByDoctor[doctor.id] ?? <DoctorReview>[];
    final int extraCount = (list.length - 2).clamp(0, 1000);
    return doctor.reviewCount + extraCount;
  }

  bool isDuplicateBooking({
    required String doctorId,
    required DateTime date,
    required String timeSlot,
    required String mobile,
  }) {
    final String normalizedMobile = mobile.replaceAll(RegExp(r'\s+'), '');
    return _bookings.any((AppointmentBooking b) {
      final bool sameDate =
          b.date.year == date.year &&
          b.date.month == date.month &&
          b.date.day == date.day;
      return b.doctorId == doctorId &&
          sameDate &&
          b.timeSlot == timeSlot &&
          b.mobile.replaceAll(RegExp(r'\s+'), '') == normalizedMobile;
    });
  }

  AppointmentBooking addBooking(AppointmentBooking booking) {
    _bookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  void markBookingCompleted(String bookingId) {
    final int index = _bookings.indexWhere((b) => b.bookingId == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(
        status: 'Completed',
        isCompletedForReview: true,
      );
      notifyListeners();
    }
  }

  void _seedInitialBookings() {
    final DateTime now = DateTime.now();
    final List<AppointmentBooking> seeded = <AppointmentBooking>[
      AppointmentBooking(
        bookingId: 'DRP-2026-4108',
        doctorId: demoDoctors[0].id,
        doctorName: demoDoctors[0].name,
        doctorPhone: demoDoctors[0].phoneNumber,
        hospitalName: demoDoctors[0].hospitalName,
        patientName: _userProfile.name,
        age: _userProfile.age,
        gender: _userProfile.gender,
        mobile: _userProfile.phone,
        email: _userProfile.email,
        date: DateTime(now.year, now.month, now.day + 1),
        timeSlot: '05:30 PM',
        consultationType: 'In-Clinic',
        symptoms: 'Seasonal fever & mild throat irritation',
        notes: 'Evening slot requested',
        consultationFee: demoDoctors[0].consultationFee,
        status: 'Confirmed',
      ),
      AppointmentBooking(
        bookingId: 'DRP-2026-3892',
        doctorId: demoDoctors[2].id,
        doctorName: demoDoctors[2].name,
        doctorPhone: demoDoctors[2].phoneNumber,
        hospitalName: demoDoctors[2].hospitalName,
        patientName: _userProfile.name,
        age: _userProfile.age,
        gender: _userProfile.gender,
        mobile: _userProfile.phone,
        email: _userProfile.email,
        date: DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 6)),
        timeSlot: '04:45 PM',
        consultationType: 'In-Clinic',
        symptoms: 'Dry scalp & mild forearm rash',
        notes: 'First follow-up visit',
        consultationFee: demoDoctors[2].consultationFee,
        status: 'Completed',
        isCompletedForReview: true,
      ),
      AppointmentBooking(
        bookingId: 'DRP-2026-3615',
        doctorId: demoDoctors[3].id,
        doctorName: demoDoctors[3].name,
        doctorPhone: demoDoctors[3].phoneNumber,
        hospitalName: demoDoctors[3].hospitalName,
        patientName: _userProfile.name,
        age: _userProfile.age,
        gender: _userProfile.gender,
        mobile: _userProfile.phone,
        email: _userProfile.email,
        date: DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 15)),
        timeSlot: '11:00 AM',
        consultationType: 'Online',
        symptoms: 'Intermittent frontal headache & eye strain',
        notes: 'Screen exposure related headache',
        consultationFee: demoDoctors[3].consultationFee,
        status: 'Completed',
        isCompletedForReview: true,
      ),
    ];
    _bookings.addAll(seeded);
    _seededBookingIds.addAll(seeded.map((AppointmentBooking b) => b.bookingId));
  }

  /// Generates a complete structured clinical prescription for any completed booking.
  DoctorPrescription prescriptionForBooking(AppointmentBooking booking) {
    final Doctor doctor = demoDoctors.firstWhere(
      (Doctor d) => d.id == booking.doctorId,
      orElse: () => demoDoctors.first,
    );
    final String dateText =
        '${booking.date.day.toString().padLeft(2, '0')}-${booking.date.month.toString().padLeft(2, '0')}-${booking.date.year}';
    final String rxNumber = booking.bookingId.replaceFirst('DRP', 'RX');

    if (booking.doctorId == 'doc_3') {
      return DoctorPrescription(
        rxNumber: rxNumber,
        bookingId: booking.bookingId,
        doctorName: doctor.name,
        doctorQualifications: doctor.qualifications,
        doctorSpeciality: doctor.speciality,
        registrationNo: 'WBMC-61842',
        hospitalName: doctor.hospitalName,
        clinicAddress: doctor.address,
        clinicPhone: doctor.phoneNumber,
        patientName: booking.patientName,
        patientAge: booking.age,
        patientGender: booking.gender,
        consultationDate: dateText,
        vitals: 'BP: 118/76 mmHg • Pulse: 74 bpm • Temp: 98.4°F • Wt: 66 kg',
        chiefComplaints: booking.symptoms,
        diagnosis: 'Mild Contact Dermatitis & Scalp Seborrhoea',
        medicines: const <PrescribedMedicine>[
          PrescribedMedicine(
            name: 'Tab. Levocetirizine 5 mg',
            dosage: '0-0-1',
            timing: 'After dinner',
            duration: '10 Days',
            instruction: 'Take at bedtime if itching persists.',
          ),
          PrescribedMedicine(
            name: 'Mometasone Furoate 0.1% Cream',
            dosage: 'Topical (HS)',
            timing: 'Night only',
            duration: '7 Days',
            instruction: 'Apply a thin layer over affected forearm patch.',
          ),
          PrescribedMedicine(
            name: 'Ketoconazole 2% Medicated Shampoo',
            dosage: 'Twice weekly',
            timing: 'During bath',
            duration: '4 Weeks',
            instruction: 'Leave on scalp for 3–5 minutes before rinsing.',
          ),
        ],
        advice: const <String>[
          'Use fragrance-free gentle cleanser and lukewarm water.',
          'Avoid scratching or harsh soaps on irritated skin.',
          'Apply moisturizer immediately after bathing.',
        ],
        followUpDate: 'After 14 Days',
      );
    }

    if (booking.doctorId == 'doc_4') {
      return DoctorPrescription(
        rxNumber: rxNumber,
        bookingId: booking.bookingId,
        doctorName: doctor.name,
        doctorQualifications: doctor.qualifications,
        doctorSpeciality: doctor.speciality,
        registrationNo: 'WBMC-49310',
        hospitalName: doctor.hospitalName,
        clinicAddress: doctor.address,
        clinicPhone: doctor.phoneNumber,
        patientName: booking.patientName,
        patientAge: booking.age,
        patientGender: booking.gender,
        consultationDate: dateText,
        vitals: 'BP: 120/78 mmHg • Pulse: 72 bpm • SpO2: 99% • Temp: 98.2°F',
        chiefComplaints: booking.symptoms,
        diagnosis: 'Tension-Type Headache with Digital Eye Strain',
        medicines: const <PrescribedMedicine>[
          PrescribedMedicine(
            name: 'Tab. Naproxen 250 mg + Domperidone',
            dosage: 'SOS',
            timing: 'After meal',
            duration: '5 Days',
            instruction:
                'Take only during acute headache episodes (max 2/day).',
          ),
          PrescribedMedicine(
            name: 'Tab. Amitriptyline 10 mg',
            dosage: '0-0-1',
            timing: '1 hr before sleep',
            duration: '21 Days',
            instruction:
                'Improves sleep quality and prevents headache recurrence.',
          ),
          PrescribedMedicine(
            name: 'Carboxymethylcellulose 0.5% Eye Drops',
            dosage: '1 drop TID',
            timing: 'Morning, Noon, Night',
            duration: '30 Days',
            instruction: 'Lubricating drops for prolonged screen work.',
          ),
        ],
        advice: const <String>[
          'Follow the 20-20-20 rule during computer/phone usage.',
          'Maintain 7–8 hours of regular sleep schedule.',
          'Stay well hydrated (2.5–3L water daily).',
        ],
        followUpDate: 'After 3 Weeks',
      );
    }

    return DoctorPrescription(
      rxNumber: rxNumber,
      bookingId: booking.bookingId,
      doctorName: doctor.name,
      doctorQualifications: doctor.qualifications,
      doctorSpeciality: doctor.speciality,
      registrationNo: 'WBMC-54289',
      hospitalName: doctor.hospitalName,
      clinicAddress: doctor.address,
      clinicPhone: doctor.phoneNumber,
      patientName: booking.patientName,
      patientAge: booking.age,
      patientGender: booking.gender,
      consultationDate: dateText,
      vitals: 'BP: 120/80 mmHg • Pulse: 76 bpm • SpO2: 99% • Temp: 98.6°F',
      chiefComplaints: booking.symptoms,
      diagnosis: '${doctor.speciality} Evaluation & Symptomatic Care',
      medicines: const <PrescribedMedicine>[
        PrescribedMedicine(
          name: 'Tab. Paracetamol 650 mg',
          dosage: '1-0-1',
          timing: 'After meal',
          duration: '5 Days',
          instruction: 'Take with plain water if discomfort or fever occurs.',
        ),
        PrescribedMedicine(
          name: 'Cap. Pantoprazole 40 mg',
          dosage: '1-0-0',
          timing: 'Before breakfast',
          duration: '7 Days',
          instruction: 'Take 30 minutes before morning meal.',
        ),
        PrescribedMedicine(
          name: 'Multivitamin & Zinc Complex',
          dosage: '0-1-0',
          timing: 'After lunch',
          duration: '15 Days',
          instruction: 'Daily nutritional & recovery support.',
        ),
      ],
      advice: const <String>[
        'Take adequate rest and consume warm balanced meals.',
        'Monitor temperature and blood pressure regularly.',
        'Contact clinic immediately if symptoms worsen.',
      ],
      followUpDate: 'After 7 Days',
    );
  }

  void cancelBooking(String bookingId) {
    final int index = _bookings.indexWhere((b) => b.bookingId == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(status: 'Cancelled');
      notifyListeners();
    }
  }

  void rescheduleBooking({
    required String bookingId,
    required DateTime newDate,
    required String newSlot,
  }) {
    final int index = _bookings.indexWhere((b) => b.bookingId == bookingId);
    if (index != -1) {
      final AppointmentBooking old = _bookings[index];
      _bookings[index] = AppointmentBooking(
        bookingId: old.bookingId,
        doctorId: old.doctorId,
        doctorName: old.doctorName,
        doctorPhone: old.doctorPhone,
        hospitalName: old.hospitalName,
        patientName: old.patientName,
        age: old.age,
        gender: old.gender,
        mobile: old.mobile,
        email: old.email,
        date: newDate,
        timeSlot: newSlot,
        consultationType: old.consultationType,
        symptoms: old.symptoms,
        notes: old.notes,
        consultationFee: old.consultationFee,
        status: 'Rescheduled',
        isCompletedForReview: old.isCompletedForReview,
      );
      notifyListeners();
    }
  }

  bool hasEligibleCompletedBooking(String doctorId) {
    return _bookings.any(
      (AppointmentBooking b) =>
          b.doctorId == doctorId && b.isCompletedForReview,
    );
  }

  void addReview({
    required String doctorId,
    required String patientName,
    required int rating,
    required String feedback,
  }) {
    final List<DoctorReview> current = _reviewsByDoctor.putIfAbsent(
      doctorId,
      () => <DoctorReview>[],
    );
    current.insert(
      0,
      DoctorReview(
        id: '${doctorId}_user_${DateTime.now().millisecondsSinceEpoch}',
        doctorId: doctorId,
        patientName: patientName.trim().isEmpty
            ? 'Verified Patient'
            : patientName.trim(),
        rating: rating,
        dateLabel: 'Verified Visit • Today',
        feedback: feedback.trim(),
        isDemoVerified: true,
      ),
    );
    notifyListeners();
  }
}
