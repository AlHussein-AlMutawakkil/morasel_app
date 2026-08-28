import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../models/letter_document.dart';
import '../../models/letter_template.dart';
import '../../models/org_profile.dart';
import '../../models/signature_info.dart';
import '../../services/pdf_service.dart';
import '../../providers/document_provider.dart';
import '../../core/constants/app_colors.dart';

class LetterPreviewScreen extends StatefulWidget {
  final LetterDocument document;
  final LetterTemplate template;
  final OrgProfile orgProfile;
  final SignatureInfo? signatureInfo;

  const LetterPreviewScreen({
    super.key,
    required this.document,
    required this.template,
    required this.orgProfile,
    this.signatureInfo,
  });

  @override
  State<LetterPreviewScreen> createState() => _LetterPreviewScreenState();
}

class _LetterPreviewScreenState extends State<LetterPreviewScreen> {
  Future<Uint8List> _generatePdfBytes() async {
    return await PdfService.generatePdf(
      document: widget.document,
      template: widget.template,
      orgProfile: widget.orgProfile,
      signatureInfo: widget.signatureInfo,
    );
  }

  Future<void> _sharePdf(BuildContext context) async {
    try {
      final bytes = await _generatePdfBytes();
      final fileName = '${widget.template.type}-${widget.document.documentNumber}.pdf';
      final path = await PdfService.savePdfFile(bytes, fileName);
      await Share.shareXFiles([XFile(path)], text: 'مراسلة: ${widget.document.subject}');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء المشاركة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveAndExport(BuildContext context) async {
    try {
      final bytes = await _generatePdfBytes();
      final fileName = '${widget.template.type}-${widget.document.documentNumber}.pdf';
      final path = await PdfService.savePdfFile(bytes, fileName);

      if (!context.mounted) return;
      final docProv = Provider.of<DocumentProvider>(context, listen: false);
      final updatedDoc = widget.document.copyWith(
        status: 'pdfGenerated',
        pdfFilePath: path,
      );
      await docProv.saveDocument(updatedDoc);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تصدير وحفظ ملف PDF بنجاح:\n$path'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء حفظ الملف: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pdfName = '${widget.template.type}-${widget.document.documentNumber}.pdf';

    return Scaffold(
      appBar: AppBar(
        title: Text('معاينة ${widget.template.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'مشاركة',
            onPressed: () => _sharePdf(context),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'تصدير PDF',
            onPressed: () => _saveAndExport(context),
          ),
        ],
      ),
      body: PdfPreview(
        build: (format) => _generatePdfBytes(),
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        previewPageMargin: const EdgeInsets.all(16),
        pdfFileName: pdfName,
        onError: (context, error) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذر عرض معاينة المراسلة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'تفاصيل الخطأ: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {});
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
