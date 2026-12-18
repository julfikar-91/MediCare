/// Represents a single medicine line on a digital clinical prescription.
class PrescribedMedicine {
  const PrescribedMedicine({
    required this.name,
    required this.dosage,
    required this.timing,
    required this.duration,
    required this.instruction,
  });

  final String name;
  final String dosage;
  final String timing;
  final String duration;
  final String instruction;
}

/// Complete digital doctor prescription associated with a completed appointment.
class DoctorPrescription {
  const DoctorPrescription({
    required this.rxNumber,
    required this.bookingId,
    required this.doctorName,
    required this.doctorQualifications,
    required this.doctorSpeciality,
    required this.registrationNo,
    required this.hospitalName,
    required this.clinicAddress,
    required this.clinicPhone,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.consultationDate,
    required this.vitals,
    required this.chiefComplaints,
    required this.diagnosis,
    required this.medicines,
    required this.advice,
    required this.followUpDate,
  });

  final String rxNumber;
  final String bookingId;
  final String doctorName;
  final String doctorQualifications;
  final String doctorSpeciality;
  final String registrationNo;
  final String hospitalName;
  final String clinicAddress;
  final String clinicPhone;
  final String patientName;
  final int patientAge;
  final String patientGender;
  final String consultationDate;
  final String vitals;
  final String chiefComplaints;
  final String diagnosis;
  final List<PrescribedMedicine> medicines;
  final List<String> advice;
  final String followUpDate;
}

/// Single observed test parameter inside a diagnostic lab report.
class LabParameterResult {
  const LabParameterResult({
    required this.parameter,
    required this.observedValue,
    required this.unit,
    required this.referenceRange,
    this.statusFlag = 'Normal',
  });

  final String parameter;
  final String observedValue;
  final String unit;
  final String referenceRange;
  final String statusFlag; // Normal, Borderline, High
}

/// Complete NABL-formatted diagnostic lab report for a completed lab test booking.
class LabDiagnosticReport {
  const LabDiagnosticReport({
    required this.reportId,
    required this.bookingId,
    required this.testName,
    required this.labName,
    required this.labAddress,
    required this.labPhone,
    required this.nablNumber,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.referredBy,
    required this.sampleType,
    required this.collectedOn,
    required this.reportedOn,
    required this.results,
    required this.clinicalRemarks,
    required this.pathologistName,
    required this.pathologistQualification,
  });

  final String reportId;
  final String bookingId;
  final String testName;
  final String labName;
  final String labAddress;
  final String labPhone;
  final String nablNumber;
  final String patientName;
  final int patientAge;
  final String patientGender;
  final String referredBy;
  final String sampleType;
  final String collectedOn;
  final String reportedOn;
  final List<LabParameterResult> results;
  final String clinicalRemarks;
  final String pathologistName;
  final String pathologistQualification;
}
