import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../models/letter_document.dart';
import '../models/letter_template.dart';
import '../models/org_profile.dart';
import '../models/signature_info.dart';

class PdfService {
  static Future<Uint8List> generatePdf({
    required LetterDocument document,
    required LetterTemplate template,
    required OrgProfile orgProfile,
    SignatureInfo? signatureInfo,
  }) async {
    final pdf = pw.Document();

    // Load Arabic Font (Cairo / Amiri)
    final fontData = await PdfGoogleFonts.cairoRegular();
    final fontBoldData = await PdfGoogleFonts.cairoBold();

    // Page format selection
    PdfPageFormat pageFormat = PdfPageFormat.a4;
    if (template.pageSetup.paperSize == 'Letter') {
      pageFormat = PdfPageFormat.letter;
    }
    if (template.pageSetup.orientation == 'Landscape') {
      pageFormat = pageFormat.landscape;
    }

    // Load Images if available
    pw.MemoryImage? logoImage;
    if (orgProfile.logoPath != null && orgProfile.logoPath!.isNotEmpty) {
      final file = File(orgProfile.logoPath!);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        logoImage = pw.MemoryImage(bytes);
      }
    }

    pw.MemoryImage? sigImage;
    if (signatureInfo?.signatureImagePath != null &&
        signatureInfo!.signatureImagePath!.isNotEmpty) {
      final file = File(signatureInfo.signatureImagePath!);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        sigImage = pw.MemoryImage(bytes);
      }
    }

    pw.MemoryImage? stampImage;
    if (signatureInfo?.stampImagePath != null &&
        signatureInfo!.stampImagePath!.isNotEmpty) {
      final file = File(signatureInfo.stampImagePath!);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        stampImage = pw.MemoryImage(bytes);
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: fontData,
          bold: fontBoldData,
        ),
        margin: pw.EdgeInsets.only(
          top: template.pageSetup.marginTop,
          bottom: template.pageSetup.marginBottom,
          left: template.pageSetup.marginLeft,
          right: template.pageSetup.marginRight,
        ),
        header: (context) {
          return pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Right Section (State, Dept)
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (orgProfile.stateName.isNotEmpty)
                          pw.Text(
                            orgProfile.stateName,
                            style: pw.TextStyle(
                                fontSize: 11, fontWeight: pw.FontWeight.bold),
                          ),
                        if (orgProfile.ministryName.isNotEmpty)
                          pw.Text(orgProfile.ministryName,
                              style: const pw.TextStyle(fontSize: 10)),
                        if (orgProfile.orgName.isNotEmpty)
                          pw.Text(orgProfile.orgName,
                              style: const pw.TextStyle(fontSize: 10)),
                        if (orgProfile.deptName.isNotEmpty)
                          pw.Text(orgProfile.deptName,
                              style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  ),
                  // Center Section (Logo or Center Text)
                  pw.Column(
                    children: [
                      if (logoImage != null)
                        pw.Image(logoImage, width: 60, height: 60)
                      else if (template.headerCenterText.isNotEmpty)
                        pw.Text(
                          template.headerCenterText,
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold),
                        ),
                    ],
                  ),
                  // Left Section (Ref No, Dates)
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('الرقم: ${document.documentNumber}',
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('التاريخ: ${document.documentDate}',
                            style: const pw.TextStyle(fontSize: 10)),
                        if (document.hijriDate != null &&
                            document.hijriDate!.isNotEmpty)
                          pw.Text('الموافق: ${document.hijriDate}',
                              style: const pw.TextStyle(fontSize: 9)),
                        if (document.priority != 'عادية')
                          pw.Container(
                            margin: const pw.EdgeInsets.only(top: 4),
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(color: PdfColors.red, width: 1),
                              borderRadius:
                                  const pw.BorderRadius.all(pw.Radius.circular(4)),
                            ),
                            child: pw.Text(
                              document.priority,
                              style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.red),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Divider(thickness: 1.5, color: PdfColors.black),
              pw.SizedBox(height: 12),
            ],
          );
        },
        footer: (context) {
          return pw.Column(
            children: [
              pw.Divider(thickness: 1, color: PdfColors.grey),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'صفحة ${context.pageNumber} من ${context.pagesCount}',
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                  ),
                  if (orgProfile.address.isNotEmpty || orgProfile.phone.isNotEmpty)
                    pw.Text(
                      '${orgProfile.address} ${orgProfile.phone.isNotEmpty ? " - هاتف: ${orgProfile.phone}" : ""}',
                      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                    ),
                ],
              ),
            ],
          );
        },
        build: (context) {
          return [
            // Recipient Greeting
            if (document.recipient.isNotEmpty) ...[
              pw.Text(
                'إلى الأخ / ${document.recipient}                        المحترم',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 6),
              pw.Text('السلام عليكم ورحمة الله وبركاته،،، وبعد:',
                  style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 16),
            ],

            // Subject Line
            if (document.subject.isNotEmpty) ...[
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.black, width: 1),
                    borderRadius:
                        const pw.BorderRadius.all(pw.Radius.circular(4)),
                  ),
                  child: pw.Text(
                    '${template.defaultSubjectPrefix} ${document.subject}',
                    style: pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold),
                  ),
                ),
              ),
              pw.SizedBox(height: 18),
            ],

            // Body Paragraphs
            pw.Text(
              document.body,
              style: const pw.TextStyle(fontSize: 12, lineSpacing: 4),
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 24),

            // Attachments if any
            if (document.attachmentsText.isNotEmpty) ...[
              pw.Text(
                'المرفقات:',
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(document.attachmentsText,
                  style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 24),
            ],

            // Signatures Section
            if (template.showSignature && signatureInfo != null) ...[
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Spacer(),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      if (signatureInfo.jobTitle.isNotEmpty)
                        pw.Text(
                          signatureInfo.jobTitle,
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold),
                        ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '${signatureInfo.rankOrTitle} ${signatureInfo.officerName}',
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 8),
                      // Signature & Stamp Images
                      pw.Stack(
                        alignment: pw.Alignment.center,
                        children: [
                          if (sigImage != null)
                            pw.Image(sigImage, width: 100, height: 50),
                          if (stampImage != null && template.showStamp)
                            pw.Padding(
                              padding: const pw.EdgeInsets.only(right: 40),
                              child: pw.Image(stampImage, width: 70, height: 70),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ];
        },
      ),
    );

    return pdf.save();
  }

  static Future<String> savePdfFile(Uint8List bytes, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final pdfDir = Directory(p.join(dir.path, 'murasil_pdfs'));
    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }
    final file = File(p.join(pdfDir.path, fileName));
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
