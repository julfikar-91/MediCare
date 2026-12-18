import 'package:material_ui/material_ui.dart';

/// Represents a user's detected or manually selected location.
class LocationInfo {
  const LocationInfo({
    required this.city,
    required this.district,
    required this.state,
    this.pinCode,
    this.isAutoDetected = false,
  });

  final String city;
  final String district;
  final String state;
  final String? pinCode;
  final bool isAutoDetected;

  String get displayLabel => '$district, $state';

  String get fullLabel {
    final String pin = (pinCode != null && pinCode!.trim().isNotEmpty)
        ? ' • $pinCode'
        : '';
    return '$city, $district, $state$pin';
  }
}

/// Speciality category displayed in the horizontal selector.
class SpecialityCategory {
  const SpecialityCategory({required this.name, required this.icon});

  final String name;
  final IconData icon;
}

/// Sorting options for the doctor discovery list.
enum DoctorSortOption {
  recommended('Recommended'),
  nearestFirst('Nearest First'),
  highestRated('Highest Rated'),
  mostExperienced('Most Experienced'),
  lowestFee('Lowest Consultation Fee');

  const DoctorSortOption(this.label);
  final String label;
}

/// Represents a doctor profile in the demo discovery system.
class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.speciality,
    required this.qualifications,
    required this.experienceYears,
    required this.hospitalName,
    required this.city,
    required this.district,
    required this.state,
    required this.pinCode,
    required this.address,
    required this.phoneNumber,
    required this.consultationFee,
    required this.rating,
    required this.reviewCount,
    required this.isAvailableToday,
    required this.nextAvailableSlot,
    required this.supportsOnline,
    required this.supportsInClinic,
    required this.availableDays,
    required this.timings,
    required this.availableSlots,
    required this.about,
    required this.services,
    required this.avatarColor,
  });

  final String id;
  final String name;
  final String speciality;
  final String qualifications;
  final int experienceYears;
  final String hospitalName;
  final String city;
  final String district;
  final String state;
  final String pinCode;
  final String address;
  final String phoneNumber;
  final int consultationFee;
  final double rating;
  final int reviewCount;
  final bool isAvailableToday;
  final String nextAvailableSlot;
  final bool supportsOnline;
  final bool supportsInClinic;
  final List<String> availableDays;
  final String timings;
  final List<String> availableSlots;
  final String about;
  final List<String> services;
  final Color avatarColor;

  String get initials {
    final List<String> parts = name
        .replaceFirst(RegExp(r'^Dr\.?\s*', caseSensitive: false), '')
        .trim()
        .split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return 'DR';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Represents a patient review (demo data or user-submitted).
class DoctorReview {
  const DoctorReview({
    required this.id,
    required this.doctorId,
    required this.patientName,
    required this.rating,
    required this.dateLabel,
    required this.feedback,
    this.isDemoVerified = true,
  });

  final String id;
  final String doctorId;
  final String patientName;
  final int rating;
  final String dateLabel;
  final String feedback;
  final bool isDemoVerified;
}

/// Represents a locally stored demo appointment booking.
class AppointmentBooking {
  const AppointmentBooking({
    required this.bookingId,
    required this.doctorId,
    required this.doctorName,
    required this.doctorPhone,
    required this.hospitalName,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.mobile,
    required this.email,
    required this.date,
    required this.timeSlot,
    required this.consultationType,
    required this.symptoms,
    required this.notes,
    required this.consultationFee,
    this.status = 'Confirmed',
    this.isCompletedForReview = false,
  });

  final String bookingId;
  final String doctorId;
  final String doctorName;
  final String doctorPhone;
  final String hospitalName;
  final String patientName;
  final int age;
  final String gender;
  final String mobile;
  final String email;
  final DateTime date;
  final String timeSlot;
  final String consultationType;
  final String symptoms;
  final String notes;
  final int consultationFee;
  final String status;
  final bool isCompletedForReview;

  AppointmentBooking copyWith({String? status, bool? isCompletedForReview}) {
    return AppointmentBooking(
      bookingId: bookingId,
      doctorId: doctorId,
      doctorName: doctorName,
      doctorPhone: doctorPhone,
      hospitalName: hospitalName,
      patientName: patientName,
      age: age,
      gender: gender,
      mobile: mobile,
      email: email,
      date: date,
      timeSlot: timeSlot,
      consultationType: consultationType,
      symptoms: symptoms,
      notes: notes,
      consultationFee: consultationFee,
      status: status ?? this.status,
      isCompletedForReview: isCompletedForReview ?? this.isCompletedForReview,
    );
  }
}
