import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../app/theme.dart';
import '../../core/utils/file_download_helper.dart';

/// Interactive PDF Preview Modal allowing inspection, printing, and direct downloading
class PdfPreviewModal extends StatelessWidget {
  final String title;
  final String fileName;
  final Future<Uint8List> Function() buildPdf;

  const PdfPreviewModal({
    super.key,
    required this.title,
    required this.fileName,
    required this.buildPdf,
  });

  /// Static helper to show the modal dialog easily from any screen
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String fileName,
    required Future<Uint8List> Function() buildPdf,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => PdfPreviewModal(
        title: title,
        fileName: fileName,
        buildPdf: buildPdf,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
      backgroundColor: AdminTheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        width: 1100,
        height: 800,
        padding: const EdgeInsets.all(AdminTheme.spacingMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                      foregroundColor: AdminTheme.primary,
                      radius: 20,
                      child: const Icon(Icons.picture_as_pdf_rounded, size: 22),
                    ),
                    const SizedBox(width: AdminTheme.spacingMD),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'معاينة التقرير الرسمي قبل الطباعة أو الحفظ ($fileName)',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 16),

            // Interactive PDF Preview Viewport
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                child: PdfPreview(
                  build: (format) => buildPdf(),
                  initialPageFormat: PdfPageFormat.a4.landscape,
                  allowPrinting: true,
                  allowSharing: true,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  maxPageWidth: 850,
                  pdfFileName: fileName.endsWith('.pdf') ? fileName : '$fileName.pdf',
                  onPrinted: (context) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم إرسال المستند للطباعة بنجاح', style: TextStyle(fontFamily: 'Cairo')),
                        backgroundColor: AdminTheme.success,
                      ),
                    );
                  },
                  onShared: (context) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تمت مشاركة الملف بنجاح', style: TextStyle(fontFamily: 'Cairo')),
                        backgroundColor: AdminTheme.info,
                      ),
                    );
                  },
                  actions: [
                    PdfPreviewAction(
                      icon: const Icon(Icons.download_rounded),
                      onPressed: (context, buildPdfBytes, pageFormat) async {
                        final bytes = await buildPdfBytes(pageFormat);
                        FileDownloadHelper.downloadPdf(bytes: bytes, fileName: fileName);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم تنزيل ملف PDF بنجاح في مجلد التنزيلات', style: TextStyle(fontFamily: 'Cairo')),
                              backgroundColor: AdminTheme.success,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
