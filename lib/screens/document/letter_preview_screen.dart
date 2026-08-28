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

class LetterPreviewScreen extends StatelessWidget {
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

  Future<Uint8List> _generatePdfBytes() async {
    return await PdfService.generatePdf(
      document: document,
      template: template,
      orgProfile: orgProfile,
      signatureInfo: signatureInfo,
    );
  }

  Future<void> _sharePdf(BuildContext context) async {
    final bytes = await _generatePdfBytes();
    final fileName = '${template.type}-${document.documentNumber}.pdf';
    final path = await PdfService.savePdfFile(bytes, fileName);
    await Share.shareXFiles([XFile(path)], text: 'مراسلة: ${document.subject}');
  }

  Future<void> _saveAndExport(BuildContext context) async {
    final bytes = await _generatePdfBytes();
    final fileName = '${template.type}-${document.documentNumber}.pdf';
    final path = await PdfService.savePdfFile(bytes, fileName);

    if (!context.mounted) return;
    final docProv = Provider.of<DocumentProvider>(context, listen: false);
    final updatedDoc = document.copyWith(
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('معاينة المراسلة'),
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
        pdfFileName: '${template.type}-${document.documentNumber}.pdf',
      ),
    );
  }
}
