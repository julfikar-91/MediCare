/// Represents a diagnostic lab test or health checkup package.
class LabTest {
  const LabTest({
    required this.id,
    required this.name,
    required this.category,
    required this.sampleType,
    required this.fastingRequired,
    required this.fastingInfo,
    required this.reportTime,
    required this.labName,
    required this.city,
    required this.district,
    required this.phoneNumber,
    required this.price,
    required this.originalPrice,
    required this.includedTestsCount,
    required this.parameters,
    required this.homeCollectionAvailable,
    required this.preparationNote,
  });

  final String id;
  final String name;
  final String category;
  final String sampleType;
  final bool fastingRequired;
  final String fastingInfo;
  final String reportTime;
  final String labName;
  final String city;
  final String district;
  final String phoneNumber;
  final int price;
  final int originalPrice;
  final int includedTestsCount;
  final List<String> parameters;
  final bool homeCollectionAvailable;
  final String preparationNote;
}

/// Represents a locally stored lab test booking created from the user's profile.
class LabBooking {
  const LabBooking({
    required this.bookingId,
    required this.testId,
    required this.testName,
    required this.labName,
    required this.labPhone,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.mobile,
    required this.collectionType,
    required this.date,
    required this.timeSlot,
    required this.price,
    this.status = 'Booked',
  });

  final String bookingId;
  final String testId;
  final String testName;
  final String labName;
  final String labPhone;
  final String patientName;
  final int age;
  final String gender;
  final String mobile;
  final String collectionType;
  final DateTime date;
  final String timeSlot;
  final int price;
  final String status;

  LabBooking copyWith({String? status}) {
    return LabBooking(
      bookingId: bookingId,
      testId: testId,
      testName: testName,
      labName: labName,
      labPhone: labPhone,
      patientName: patientName,
      age: age,
      gender: gender,
      mobile: mobile,
      collectionType: collectionType,
      date: date,
      timeSlot: timeSlot,
      price: price,
      status: status ?? this.status,
    );
  }
}
