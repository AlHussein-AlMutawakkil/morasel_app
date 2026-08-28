import 'dart:io';
import 'package:flutter/foundation.dart';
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
  /// Safely load regular and bold fonts with fallback for offline mode
  static Future<Map<String, pw.Font>> _loadFonts() async {
    pw.Font baseFont;
    pw.Font boldFont;

    try {
      baseFont = await PdfGoogleFonts.cairoRegular();
      boldFont = await PdfGoogleFonts.cairoBold();
    } catch (e) {
      debugPrint('PdfService: Failed to load Cairo from Google Fonts: $e');
      try {
        baseFont = await PdfGoogleFonts.amiriRegular();
        boldFont = await PdfGoogleFonts.amiriBold();
      } catch (e2) {
        debugPrint('PdfService: Failed to load Amiri from Google Fonts: $e2');
        baseFont = pw.Font.helvetica();
        boldFont = pw.Font.helveticaBold();
      }
    }

    return {'base': baseFont, 'bold': boldFont};
  }

  /// Main method to generate PDF document bytes
  static Future<Uint8List> generatePdf({
    required LetterDocument document,
    required LetterTemplate template,
    required OrgProfile orgProfile,
    SignatureInfo? signatureInfo,
  }) async {
    final pdf = pw.Document();

    final fonts = await _loadFonts();
    final fontData = fonts['base']!;
    final fontBoldData = fonts['bold']!;

    // Page format selection
    PdfPageFormat pageFormat = PdfPageFormat.a4;
    if (template.pageSetup.paperSize == 'Letter') {
      pageFormat = PdfPageFormat.letter;
    }
    if (template.pageSetup.orientation == 'Landscape') {
      pageFormat = pageFormat.landscape;
    }

    // Load Images safely with error handling
    pw.MemoryImage? logoImage;
    if (orgProfile.logoPath != null && orgProfile.logoPath!.isNotEmpty) {
      try {
        final file = File(orgProfile.logoPath!);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) {
            logoImage = pw.MemoryImage(bytes);
          }
        }
      } catch (e) {
        debugPrint('PdfService: Failed to load logo image: $e');
      }
    }

    pw.MemoryImage? sigImage;
    if (signatureInfo?.signatureImagePath != null &&
        signatureInfo!.signatureImagePath!.isNotEmpty) {
      try {
        final file = File(signatureInfo.signatureImagePath!);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) {
            sigImage = pw.MemoryImage(bytes);
          }
        }
      } catch (e) {
        debugPrint('PdfService: Failed to load signature image: $e');
      }
    }

    pw.MemoryImage? stampImage;
    if (signatureInfo?.stampImagePath != null &&
        signatureInfo!.stampImagePath!.isNotEmpty) {
      try {
        final file = File(signatureInfo.stampImagePath!);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) {
            stampImage = pw.MemoryImage(bytes);
          }
        }
      } catch (e) {
        debugPrint('PdfService: Failed to load stamp image: $e');
      }
    }

    final isMemoType = template.type == 'مذكرة إدارية' ||
        template.name.contains('مذكرة') ||
        template.type == 'تعميم' ||
        template.type == 'تقرير' ||
        template.type == 'محضر';

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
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
          buildBackground: (context) {
            if (template.pageSetup.borderEnabled) {
              return pw.FullPage(
                ignoreMargins: true,
                child: pw.Container(
                  margin: pw.EdgeInsets.all(template.pageSetup.borderMargin),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(
                      color: PdfColors.black,
                      width: template.pageSetup.borderWidth,
                    ),
                  ),
                ),
              );
            }
            return pw.SizedBox();
          },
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
                        if (template.headerRightText.isNotEmpty)
                          pw.Text(template.headerRightText,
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
                        if (template.headerLeftText.isNotEmpty)
                          pw.Text(template.headerLeftText,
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
          final List<pw.Widget> content = [];

          // Document Type Header Banner for Memos/Administrative documents
          if (isMemoType || template.type.isNotEmpty) {
            content.add(
              pw.Center(
                child: pw.Text(
                  template.name.isNotEmpty ? template.name : template.type,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline,
                  ),
                ),
              ),
            );
            content.add(pw.SizedBox(height: 12));
          }

          // Recipient & Sender Section
          if (isMemoType) {
            // Administrative Memo layout (من / إلى)
            final senderName = document.sender.isNotEmpty
                ? document.sender
                : (orgProfile.deptName.isNotEmpty
                    ? orgProfile.deptName
                    : orgProfile.orgName);
            if (senderName.isNotEmpty) {
              content.add(
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('من: ', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Expanded(child: pw.Text(senderName, style: const pw.TextStyle(fontSize: 12))),
                  ],
                ),
              );
              content.add(pw.SizedBox(height: 4));
            }
            if (document.recipient.isNotEmpty) {
              content.add(
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('إلى: ', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Expanded(child: pw.Text(document.recipient, style: const pw.TextStyle(fontSize: 12))),
                  ],
                ),
              );
              content.add(pw.SizedBox(height: 12));
            }
          } else {
            // Formal Letter layout
            if (document.recipient.isNotEmpty) {
              content.add(
                pw.Text(
                  'إلى الأخ / ${document.recipient}                        المحترم',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              );
              content.add(pw.SizedBox(height: 6));
              content.add(
                pw.Text('السلام عليكم ورحمة الله وبركاته،،، وبعد:',
                    style: const pw.TextStyle(fontSize: 12)),
              );
              content.add(pw.SizedBox(height: 16));
            }
          }

          // Subject Line
          if (document.subject.isNotEmpty) {
            final prefix = template.defaultSubjectPrefix.isNotEmpty
                ? template.defaultSubjectPrefix
                : 'الموضوع/';
            content.add(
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
                    '$prefix ${document.subject}',
                    style: pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold),
                  ),
                ),
              ),
            );
            content.add(pw.SizedBox(height: 18));
          }

          // Formatted Body Paragraphs
          content.addAll(
            _buildBodyWidgets(document.body, fontData, fontBoldData),
          );
          content.add(pw.SizedBox(height: 24));

          // Attachments if any
          if (document.attachmentsText.isNotEmpty) {
            content.add(
              pw.Text(
                'المرفقات:',
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
            );
            content.add(
              pw.Text(document.attachmentsText,
                  style: const pw.TextStyle(fontSize: 10)),
            );
            content.add(pw.SizedBox(height: 24));
          }

          // Signatures Section
          if (template.showSignature && signatureInfo != null) {
            content.add(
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
            );
          }

          return content;
        },
      ),
    );

    return pdf.save();
  }

  /// Helper to convert raw body text into formatted PDF widgets (bold, italic, bullets)
  static List<pw.Widget> _buildBodyWidgets(
      String text, pw.Font baseFont, pw.Font boldFont) {
    final List<pw.Widget> widgets = [];
    if (text.trim().isEmpty) return widgets;

    final lines = text.split('\n');

    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        widgets.add(pw.SizedBox(height: 6));
        continue;
      }

      bool isBullet = false;
      String content = line;
      if (trimmed.startsWith('- ') || trimmed.startsWith('• ') || trimmed.startsWith('* ')) {
        isBullet = true;
        content = trimmed.substring(2);
      }

      final spans = _parseInlineSpans(content, baseFont, boldFont);

      if (isBullet) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(right: 12, bottom: 4),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('• ',
                    style: pw.TextStyle(
                        font: boldFont, fontSize: 12, lineSpacing: 4)),
                pw.Expanded(
                  child: pw.RichText(
                    text: pw.TextSpan(children: spans),
                    textAlign: pw.TextAlign.justify,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.RichText(
              text: pw.TextSpan(children: spans),
              textAlign: pw.TextAlign.justify,
            ),
          ),
        );
      }
    }

    return widgets;
  }

  /// Helper to parse inline **bold** and *italic* markdown tags into TextSpans
  static List<pw.InlineSpan> _parseInlineSpans(
      String text, pw.Font baseFont, pw.Font boldFont) {
    final List<pw.InlineSpan> spans = [];
    final RegExp exp = RegExp(r'(\*\*.*?\*\*|\*.*?\*)');
    int start = 0;

    for (final match in exp.allMatches(text)) {
      if (match.start > start) {
        spans.add(pw.TextSpan(
          text: text.substring(start, match.start),
          style: pw.TextStyle(font: baseFont, fontSize: 12, lineSpacing: 4),
        ));
      }

      final matchedText = match.group(0)!;
      if (matchedText.startsWith('**') && matchedText.endsWith('**')) {
        spans.add(pw.TextSpan(
          text: matchedText.substring(2, matchedText.length - 2),
          style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              lineSpacing: 4),
        ));
      } else if (matchedText.startsWith('*') && matchedText.endsWith('*')) {
        spans.add(pw.TextSpan(
          text: matchedText.substring(1, matchedText.length - 1),
          style: pw.TextStyle(
              font: baseFont,
              fontSize: 12,
              fontStyle: pw.FontStyle.italic,
              lineSpacing: 4),
        ));
      }

      start = match.end;
    }

    if (start < text.length) {
      spans.add(pw.TextSpan(
        text: text.substring(start),
        style: pw.TextStyle(font: baseFont, fontSize: 12, lineSpacing: 4),
      ));
    }

    return spans;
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
