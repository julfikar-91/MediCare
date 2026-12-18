import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import 'package:dr_pro/models/medical_records.dart';
import 'package:dr_pro/services/medical_document_service.dart';
import 'package:dr_pro/theme/app_colors.dart';

/// Opens the actual generated Doctor Prescription PDF directly inside the app,
/// with Download PDF and Share actions.
class PrescriptionViewerPage extends StatefulWidget {
  const PrescriptionViewerPage({super.key, required this.prescription});

  final DoctorPrescription prescription;

  @override
  State<PrescriptionViewerPage> createState() => _PrescriptionViewerPageState();
}

class _PrescriptionViewerPageState extends State<PrescriptionViewerPage> {
  bool _isBusy = false;
  Future<Uint8List>? _pdfFuture;

  Future<Uint8List> _loadPdf(PdfPageFormat _) {
    return _pdfFuture ??= MedicalDocumentService.instance.buildPrescriptionPdf(
      widget.prescription,
    );
  }

  Future<void> _downloadPdf() async {
    if (_isBusy) {
      return;
    }
    setState(() => _isBusy = true);
    try {
      final String savedPath = await MedicalDocumentService.instance
          .downloadPrescription(widget.prescription);
      if (!mounted) {
        return;
      }
      final String fileName = savedPath.split(RegExp(r'[/\\]')).last;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.successGreen,
            content: Text('Prescription saved as $fileName'),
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
            content: Text('Unable to save prescription PDF right now.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _sharePdf() async {
    if (_isBusy) {
      return;
    }
    setState(() => _isBusy = true);
    try {
      await MedicalDocumentService.instance.sharePrescription(
        widget.prescription,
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
            content: Text('Unable to share prescription right now.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final DoctorPrescription rx = widget.prescription;

    return _DirectPdfViewerScaffold(
      appBarTitle: 'Digital Prescription',
      documentId: rx.rxNumber,
      subtitle: '${rx.doctorName} • ${rx.hospitalName}',
      badgeLabel: 'Verified Rx PDF',
      badgeColor: AppColors.primaryEmerald,
      pdfBuilder: _loadPdf,
      isBusy: _isBusy,
      shareTooltip: 'Share Prescription',
      downloadTooltip: 'Download Prescription',
      onShare: _sharePdf,
      onDownload: _downloadPdf,
    );
  }
}

/// Opens the actual generated NABL Diagnostic Lab Report PDF directly inside the app,
/// with Download PDF and Share actions.
class LabReportViewerPage extends StatefulWidget {
  const LabReportViewerPage({super.key, required this.report});

  final LabDiagnosticReport report;

  @override
  State<LabReportViewerPage> createState() => _LabReportViewerPageState();
}

class _LabReportViewerPageState extends State<LabReportViewerPage> {
  bool _isBusy = false;
  Future<Uint8List>? _pdfFuture;

  Future<Uint8List> _loadPdf(PdfPageFormat _) {
    return _pdfFuture ??= MedicalDocumentService.instance.buildLabReportPdf(
      widget.report,
    );
  }

  Future<void> _downloadPdf() async {
    if (_isBusy) {
      return;
    }
    setState(() => _isBusy = true);
    try {
      final String savedPath = await MedicalDocumentService.instance
          .downloadLabReport(widget.report);
      if (!mounted) {
        return;
      }
      final String fileName = savedPath.split(RegExp(r'[/\\]')).last;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.successGreen,
            content: Text('Lab report saved as $fileName'),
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
            content: Text('Unable to save lab report PDF right now.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _sharePdf() async {
    if (_isBusy) {
      return;
    }
    setState(() => _isBusy = true);
    try {
      await MedicalDocumentService.instance.shareLabReport(widget.report);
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
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final LabDiagnosticReport report = widget.report;

    return _DirectPdfViewerScaffold(
      appBarTitle: 'Diagnostic Lab Report',
      documentId: report.reportId,
      subtitle: '${report.testName} • ${report.labName}',
      badgeLabel: 'NABL PDF',
      badgeColor: AppColors.successGreen,
      pdfBuilder: _loadPdf,
      isBusy: _isBusy,
      shareTooltip: 'Share Report',
      downloadTooltip: 'Download Report',
      onShare: _sharePdf,
      onDownload: _downloadPdf,
    );
  }
}

class _DirectPdfViewerScaffold extends StatelessWidget {
  const _DirectPdfViewerScaffold({
    required this.appBarTitle,
    required this.documentId,
    required this.subtitle,
    required this.badgeLabel,
    required this.badgeColor,
    required this.pdfBuilder,
    required this.isBusy,
    required this.shareTooltip,
    required this.downloadTooltip,
    required this.onShare,
    required this.onDownload,
  });

  final String appBarTitle;
  final String documentId;
  final String subtitle;
  final String badgeLabel;
  final Color badgeColor;
  final LayoutCallback pdfBuilder;
  final bool isBusy;
  final String shareTooltip;
  final String downloadTooltip;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          appBarTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: isBusy ? null : onShare,
            tooltip: shareTooltip,
            icon: const Icon(
              Icons.share_rounded,
              color: AppColors.primaryEmerald,
            ),
          ),
          IconButton(
            onPressed: isBusy ? null : onDownload,
            tooltip: downloadTooltip,
            icon: const Icon(
              Icons.download_rounded,
              color: AppColors.primaryEmerald,
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.picture_as_pdf_rounded,
                    size: 18,
                    color: badgeColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        documentId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeLabel,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PdfPreview(
              build: pdfBuilder,
              useActions: false,
              allowPrinting: false,
              allowSharing: false,
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
              maxPageWidth: 640,
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              scrollViewDecoration: const BoxDecoration(
                color: AppColors.creamBackground,
              ),
              pdfPreviewPageDecoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x14101B33),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              loadingWidget: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryEmerald,
                ),
              ),
              onError: (BuildContext context, Object error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Unable to render PDF preview on this device. You can still use Download PDF or Share below.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isBusy ? null : onShare,
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Share'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryEmerald,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: isBusy ? null : onDownload,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(isBusy ? 'Processing...' : 'Download PDF'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryEmerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
