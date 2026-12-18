import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'package:dr_pro/models/medical_records.dart';

/// Generates, saves, and shares PDF Doctor Prescriptions and Diagnostic Lab Reports.
class MedicalDocumentService {
  MedicalDocumentService._internal();

  static final MedicalDocumentService instance =
      MedicalDocumentService._internal();

  @visibleForTesting
  Future<String> Function(String fileName, Uint8List bytes)? downloadOverride;

  @visibleForTesting
  Future<void> Function(String fileName, String subject, String text)?
  shareOverride;

  String _pdfSafe(String value) {
    return value
        .replaceAll('•', '|')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('µ', 'u')
        .replaceAll('₹', 'Rs.');
  }

  /// Builds a clean, clinical PDF prescription document.
  Future<Uint8List> buildPrescriptionPdf(DoctorPrescription rx) async {
    final pw.Document doc = pw.Document();
    const PdfColor primaryBlue = PdfColor.fromInt(0xFF0866E8);
    const PdfColor darkNavy = PdfColor.fromInt(0xFF101B33);
    const PdfColor mutedSlate = PdfColor.fromInt(0xFF64748B);
    const PdfColor softBlueBg = PdfColor.fromInt(0xFFF3F8FF);
    const PdfColor borderColor = PdfColor.fromInt(0xFFDCE8FC);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return <pw.Widget>[
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: softBlueBg,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: borderColor),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: <pw.Widget>[
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Text(
                          rx.hospitalName,
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: primaryBlue,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          rx.clinicAddress,
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: mutedSlate,
                          ),
                        ),
                        pw.Text(
                          'Helpline: ${rx.clinicPhone}',
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: mutedSlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: <pw.Widget>[
                      pw.Text(
                        rx.doctorName,
                        style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: darkNavy,
                        ),
                      ),
                      pw.Text(
                        rx.doctorQualifications,
                        style: const pw.TextStyle(
                          fontSize: 9.5,
                          color: darkNavy,
                        ),
                      ),
                      pw.Text(
                        '${rx.doctorSpeciality} | Reg: ${rx.registrationNo}',
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderColor),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: <pw.Widget>[
                      pw.Text(
                        'Patient: ${rx.patientName} (${rx.patientAge} yrs / ${rx.patientGender})',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: darkNavy,
                        ),
                      ),
                      pw.Text(
                        'Date: ${rx.consultationDate}  |  Rx: ${rx.rxNumber}',
                        style: const pw.TextStyle(
                          fontSize: 9.5,
                          color: mutedSlate,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Vitals: ${_pdfSafe(rx.vitals)}',
                    style: const pw.TextStyle(fontSize: 9.5, color: darkNavy),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Clinical Assessment & Diagnosis',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: darkNavy,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Chief Complaints: ${rx.chiefComplaints}',
              style: const pw.TextStyle(fontSize: 10, color: mutedSlate),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Diagnosis: ${rx.diagnosis}',
              style: pw.TextStyle(
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
                color: darkNavy,
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Rx  Prescribed Medications',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: primaryBlue,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 9.5,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: primaryBlue),
              cellStyle: const pw.TextStyle(fontSize: 9.5, color: darkNavy),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              border: pw.TableBorder.all(color: borderColor),
              headers: <String>[
                'Medicine',
                'Dosage',
                'Timing',
                'Duration',
                'Notes',
              ],
              data: rx.medicines
                  .map(
                    (PrescribedMedicine m) => <String>[
                      _pdfSafe(m.name),
                      _pdfSafe(m.dosage),
                      _pdfSafe(m.timing),
                      _pdfSafe(m.duration),
                      _pdfSafe(m.instruction),
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Clinical Advice',
              style: pw.TextStyle(
                fontSize: 11.5,
                fontWeight: pw.FontWeight.bold,
                color: darkNavy,
              ),
            ),
            pw.SizedBox(height: 4),
            ...rx.advice.map(
              (String tip) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text(
                  '- ${_pdfSafe(tip)}',
                  style: const pw.TextStyle(fontSize: 9.8, color: darkNavy),
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Next Follow-Up: ${rx.followUpDate}',
              style: pw.TextStyle(
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
                color: primaryBlue,
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: <pw.Widget>[
                  pw.Text(
                    rx.doctorName,
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: darkNavy,
                    ),
                  ),
                  pw.Text(
                    'Digitally Verified | ${rx.doctorSpeciality}',
                    style: const pw.TextStyle(fontSize: 9, color: mutedSlate),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );
    return doc.save();
  }

  /// Builds an authentic NABL-formatted PDF diagnostic laboratory report.
  Future<Uint8List> buildLabReportPdf(LabDiagnosticReport report) async {
    final pw.Document doc = pw.Document();
    const PdfColor primaryBlue = PdfColor.fromInt(0xFF0866E8);
    const PdfColor successGreen = PdfColor.fromInt(0xFF16A36A);
    const PdfColor darkNavy = PdfColor.fromInt(0xFF101B33);
    const PdfColor mutedSlate = PdfColor.fromInt(0xFF64748B);
    const PdfColor softBlueBg = PdfColor.fromInt(0xFFF3F8FF);
    const PdfColor borderColor = PdfColor.fromInt(0xFFDCE8FC);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return <pw.Widget>[
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: softBlueBg,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: borderColor),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Text(
                          report.labName,
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: primaryBlue,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          report.labAddress,
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: mutedSlate,
                          ),
                        ),
                        pw.Text(
                          'Phone: ${report.labPhone} | ${report.nablNumber}',
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: successGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: <pw.Widget>[
                      pw.Text(
                        'DIAGNOSTIC REPORT',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: darkNavy,
                        ),
                      ),
                      pw.Text(
                        'Report ID: ${report.reportId}',
                        style: const pw.TextStyle(
                          fontSize: 9.5,
                          color: mutedSlate,
                        ),
                      ),
                      pw.Text(
                        'Booking ID: ${report.bookingId}',
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: borderColor),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: <pw.Widget>[
                      pw.Text(
                        'Patient: ${report.patientName} (${report.patientAge} yrs / ${report.patientGender})',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: darkNavy,
                        ),
                      ),
                      pw.Text(
                        'Ref. By: ${report.referredBy}',
                        style: const pw.TextStyle(
                          fontSize: 9.5,
                          color: mutedSlate,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'Sample: ${_pdfSafe(report.sampleType)}  |  Collected: ${_pdfSafe(report.collectedOn)}  |  Reported: ${_pdfSafe(report.reportedOn)}',
                    style: const pw.TextStyle(fontSize: 9.5, color: darkNavy),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              report.testName,
              style: pw.TextStyle(
                fontSize: 13.5,
                fontWeight: pw.FontWeight.bold,
                color: darkNavy,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 9.5,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: primaryBlue),
              cellStyle: const pw.TextStyle(fontSize: 9.5, color: darkNavy),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              border: pw.TableBorder.all(color: borderColor),
              headers: <String>[
                'Investigation',
                'Observed',
                'Unit',
                'Biological Ref.',
                'Status',
              ],
              data: report.results
                  .map(
                    (LabParameterResult r) => <String>[
                      _pdfSafe(r.parameter),
                      _pdfSafe(r.observedValue),
                      _pdfSafe(r.unit),
                      _pdfSafe(r.referenceRange),
                      _pdfSafe(r.statusFlag),
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              'Pathologist Remarks',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: darkNavy,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              report.clinicalRemarks,
              style: const pw.TextStyle(fontSize: 9.8, color: mutedSlate),
            ),
            pw.SizedBox(height: 24),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: <pw.Widget>[
                  pw.Text(
                    report.pathologistName,
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: darkNavy,
                    ),
                  ),
                  pw.Text(
                    '${report.pathologistQualification} | Digitally Signed',
                    style: const pw.TextStyle(fontSize: 9, color: mutedSlate),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );
    return doc.save();
  }

  Future<String> _savePdfFile(String fileName, Uint8List bytes) async {
    if (downloadOverride != null) {
      return downloadOverride!(fileName, bytes);
    }

    Directory? targetDir;
    try {
      targetDir = await getApplicationDocumentsDirectory();
    } catch (_) {
      try {
        targetDir = await getTemporaryDirectory();
      } catch (_) {
        targetDir = Directory.systemTemp;
      }
    }

    final File file = File(
      '${targetDir.path}${Platform.pathSeparator}$fileName',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String> downloadPrescription(DoctorPrescription rx) async {
    final Uint8List bytes = await buildPrescriptionPdf(rx);
    final String safeId = rx.rxNumber.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    return _savePdfFile('Nirmanakaya_Prescription_$safeId.pdf', bytes);
  }

  Future<String> downloadLabReport(LabDiagnosticReport report) async {
    final Uint8List bytes = await buildLabReportPdf(report);
    final String safeId = report.reportId.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    return _savePdfFile('Nirmanakaya_LabReport_$safeId.pdf', bytes);
  }

  Future<void> sharePrescription(DoctorPrescription rx) async {
    final String summary =
        'Nirmanakaya Prescription (${rx.rxNumber})\nDoctor: ${rx.doctorName} (${rx.doctorSpeciality})\nPatient: ${rx.patientName}\nDiagnosis: ${rx.diagnosis}\nFollow-up: ${rx.followUpDate}';
    if (shareOverride != null) {
      await shareOverride!(
        'Nirmanakaya_Prescription_${rx.rxNumber}.pdf',
        'Prescription - ${rx.doctorName}',
        summary,
      );
      return;
    }

    final Uint8List bytes = await buildPrescriptionPdf(rx);
    Directory dir;
    try {
      dir = await getTemporaryDirectory();
    } catch (_) {
      dir = Directory.systemTemp;
    }
    final String safeId = rx.rxNumber.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    final File file = File(
      '${dir.path}${Platform.pathSeparator}Nirmanakaya_Prescription_$safeId.pdf',
    );
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Doctor Prescription • ${rx.doctorName}',
        text: summary,
      ),
    );
  }

  Future<void> shareLabReport(LabDiagnosticReport report) async {
    final String summary =
        'Nirmanakaya Diagnostic Report (${report.reportId})\nTest: ${report.testName}\nLab: ${report.labName}\nPatient: ${report.patientName}\nRemarks: ${report.clinicalRemarks}';
    if (shareOverride != null) {
      await shareOverride!(
        'Nirmanakaya_LabReport_${report.reportId}.pdf',
        'Lab Report - ${report.testName}',
        summary,
      );
      return;
    }

    final Uint8List bytes = await buildLabReportPdf(report);
    Directory dir;
    try {
      dir = await getTemporaryDirectory();
    } catch (_) {
      dir = Directory.systemTemp;
    }
    final String safeId = report.reportId.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    final File file = File(
      '${dir.path}${Platform.pathSeparator}Nirmanakaya_LabReport_$safeId.pdf',
    );
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Lab Report • ${report.testName}',
        text: summary,
      ),
    );
  }
}
