import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// PDF Generator for Academic Attendance Reports & Official Rosters
class PdfDocumentGenerator {
  /// Generates a structured PDF document for attendance reports
  static Future<Uint8List> generateAttendanceReportPdf({
    required String title,
    required String subtitle,
    required List<String> headers,
    required List<List<String>> dataRows,
    Map<String, String>? metadata,
    String? summaryText,
  }) async {
    final pdf = pw.Document();

    // Load standard font for Arabic and Latin text
    final font = await PdfGoogleFonts.cairoRegular();
    final fontBold = await PdfGoogleFonts.cairoBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        textDirection: pw.TextDirection.rtl,
        header: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 12),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: PdfColors.blue900, width: 2)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'الجمهورية اليمنية - وزارة التعليم العالي والبحث العلمي',
                      style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      'نظام التحضير الذكي للجامعات (Smart University Attendance System)',
                      style: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColors.blue900),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'تاريخ التقرير: ${DateTime.now().toString().split(' ')[0]}',
                      style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      'صفحة ${context.pageNumber} من ${context.pagesCount}',
                      style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey700),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(top: 8),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 1)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'وثيقة رسمية صادرة آلياً من نظام إدارة الحضور الأكاديمي والتحقق البيومتري',
                  style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey600),
                ),
                pw.Text(
                  'ختم وتوقيع رئيس القسم / شؤون الطلاب: ____________________',
                  style: pw.TextStyle(font: fontBold, fontSize: 8, color: PdfColors.grey800),
                ),
              ],
            ),
          );
        },
        build: (pw.Context context) => [
          pw.SizedBox(height: 12),
          // Title & Metadata Section
          pw.Center(
            child: pw.Text(
              title,
              style: pw.TextStyle(font: fontBold, fontSize: 16, color: PdfColors.blue900),
            ),
          ),
          pw.Center(
            child: pw.Text(
              subtitle,
              style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700),
            ),
          ),
          pw.SizedBox(height: 12),

          // Metadata Grid
          if (metadata != null && metadata.isNotEmpty) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: metadata.entries.map((entry) {
                  return pw.Column(
                    children: [
                      pw.Text(
                        entry.key,
                        style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey600),
                      ),
                      pw.Text(
                        entry.value,
                        style: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColors.black),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            pw.SizedBox(height: 12),
          ],

          // Data Table
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: dataRows,
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
            cellStyle: pw.TextStyle(font: font, fontSize: 8),
            cellAlignment: pw.Alignment.center,
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            rowDecoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5)),
            ),
          ),
          pw.SizedBox(height: 12),

          // Summary Note
          if (summaryText != null) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(6),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                summaryText,
                style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.blue900),
              ),
            ),
          ],
        ],
      ),
    );

    return pdf.save();
  }
}
