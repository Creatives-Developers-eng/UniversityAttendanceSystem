import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/utils/file_download_helper.dart';
import '../../core/utils/pdf_document_generator.dart';
import '../../shared/widgets/pdf_preview_modal.dart';
import 'models/report_model.dart';
import 'services/reports_service.dart';

/// ReportPreviewDialog: Modal for previewing compiled report rows and triggering PDF / Excel downloads
class ReportPreviewDialog extends StatelessWidget {
  final ReportFilterModel filter;
  final List<ReportRowItem> rows;
  final ReportsService reportsService;

  const ReportPreviewDialog({
    super.key,
    required this.filter,
    required this.rows,
    required this.reportsService,
  });

  @override
  Widget build(BuildContext context) {
    final total = rows.length;
    final debarredCount = rows.where((r) => r.isDebarred).length;
    final warningCount = rows.where((r) => r.isWarning).length;
    final safeCount = rows.where((r) => r.isSafe).length;
    final avgAttendance = rows.isNotEmpty
        ? (rows.map((r) => r.attendanceRate).reduce((a, b) => a + b) / rows.length * 100)
        : 0.0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1080, maxHeight: 720),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                        foregroundColor: AdminTheme.primary,
                        radius: 22,
                        child: const Icon(Icons.analytics_outlined, size: 24),
                      ),
                      const SizedBox(width: AdminTheme.spacingMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              filter.reportType.titleArabic,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            const Text(
                              'معاينة الكشف الأكاديمي الرسمي وتدقيق البيانات قبل التصدير والطباعة',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                color: AdminTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AdminTheme.spacingMD),

            // Summary Metrics Bar
            Row(
              children: [
                _buildSummaryBadge('إجمالي الطلاب المشمولين', '$total', AdminTheme.textPrimary),
                const SizedBox(width: AdminTheme.spacingMD),
                _buildSummaryBadge('متوسط نسبة الحضور', '${avgAttendance.toStringAsFixed(1)}%', AdminTheme.primary),
                const SizedBox(width: AdminTheme.spacingMD),
                _buildSummaryBadge('طلاب منتظمون', '$safeCount', AdminTheme.success),
                const SizedBox(width: AdminTheme.spacingMD),
                _buildSummaryBadge('إنذارات حرمان (>15%)', '$warningCount', AdminTheme.warning),
                const SizedBox(width: AdminTheme.spacingMD),
                _buildSummaryBadge('حرمان نهائي (>25%)', '$debarredCount', AdminTheme.error),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingMD),

            // Preview Table
            Expanded(
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  side: const BorderSide(color: AdminTheme.border),
                ),
                child: rows.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد بيانات مطابقة لمعايير التقرير المحددة',
                          style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted),
                        ),
                      )
                    : SingleChildScrollView(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                            columns: const [
                              DataColumn(label: Text('الرقم الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('اسم الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('المقرر والشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('الجلسات الكلية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('حضور', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('غياب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('أعذار', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('نسبة الحضور', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('نسبة الغياب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('حالة الحرمان الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                            ],
                            rows: List.generate(rows.length, (index) {
                              final r = rows[index];
                              return DataRow(
                                color: WidgetStateProperty.resolveWith<Color?>((states) {
                                  if (r.isDebarred) return AdminTheme.errorLight.withValues(alpha: 0.3);
                                  if (r.isWarning) return AdminTheme.warningLight.withValues(alpha: 0.3);
                                  return null;
                                }),
                                cells: [
                                  DataCell(Text(r.studentNumber, style: const TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700))),
                                  DataCell(Text(r.studentName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                                  DataCell(Text('${r.courseName} • ${r.sectionName}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                                  DataCell(Text('${r.totalSessions}', style: const TextStyle(fontFamily: 'RobotoMono'))),
                                  DataCell(Text('${r.presentCount}', style: const TextStyle(fontFamily: 'RobotoMono', color: AdminTheme.success, fontWeight: FontWeight.w700))),
                                  DataCell(Text('${r.absentCount}', style: const TextStyle(fontFamily: 'RobotoMono', color: AdminTheme.error, fontWeight: FontWeight.w700))),
                                  DataCell(Text('${r.excusedCount}', style: const TextStyle(fontFamily: 'RobotoMono', color: AdminTheme.warning))),
                                  DataCell(Text('${(r.attendanceRate * 100).toStringAsFixed(1)}%', style: const TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700))),
                                  DataCell(Text('${(r.absenceRate * 100).toStringAsFixed(1)}%', style: TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700, color: r.isDebarred ? AdminTheme.error : AdminTheme.textPrimary))),
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getDebarmentColor(r.debarmentStatus).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        r.debarmentStatusArabic,
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _getDebarmentColor(r.debarmentStatus),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),

            // Export Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إغلاق المعاينة', style: TextStyle(fontFamily: 'Cairo')),
                ),
                Row(
                  children: [
                    OutlinedButton.icon(
                      key: const Key('download_excel_btn'),
                      onPressed: rows.isEmpty
                          ? null
                          : () {
                              final csv = reportsService.generateCsvReport(rows, reportTitle: filter.reportType.titleArabic);
                              final fileName = 'تقرير_${filter.reportType.titleArabic}_${DateTime.now().millisecondsSinceEpoch}.csv';
                              FileDownloadHelper.downloadCsv(content: csv, fileName: fileName);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم تنزيل ملف الإكسل (CSV) بنجاح في مجلد التنزيلات', style: TextStyle(fontFamily: 'Cairo')),
                                  backgroundColor: AdminTheme.success,
                                ),
                              );
                              Navigator.of(context).pop();
                            },
                      icon: const Icon(Icons.table_chart_outlined, size: 18),
                      label: const Text('تصدير Excel (CSV)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminTheme.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                      ),
                    ),
                    const SizedBox(width: AdminTheme.spacingMD),
                    ElevatedButton.icon(
                      key: const Key('download_pdf_btn'),
                      onPressed: rows.isEmpty
                          ? null
                          : () async {
                              await reportsService.downloadReportPdf(filter, rows);
                              if (context.mounted) {
                                final fileName = 'تقرير_${filter.reportType.titleArabic}_${DateTime.now().millisecondsSinceEpoch}.pdf';
                                await PdfPreviewModal.show(
                                  context: context,
                                  title: filter.reportType.titleArabic,
                                  fileName: fileName,
                                  buildPdf: () => PdfDocumentGenerator.generateAttendanceReportPdf(
                                    title: filter.reportType.titleArabic,
                                    subtitle: 'تقرير رسمي معتمد للحضور والغياب الأكاديمي',
                                    headers: const [
                                      'الرقم الأكاديمي',
                                      'اسم الطالب',
                                      'المقرر / الشعبة',
                                      'الجلسات',
                                      'حضور',
                                      'غياب',
                                      'نسبة الحضور',
                                      'حالة الحرمان',
                                    ],
                                    dataRows: rows.map((r) => [
                                      r.studentNumber,
                                      r.studentName,
                                      '${r.courseName} - ${r.sectionName}',
                                      '${r.totalSessions}',
                                      '${r.presentCount}',
                                      '${r.absentCount}',
                                      '${(r.attendanceRate * 100).toStringAsFixed(1)}%',
                                      r.debarmentStatusArabic,
                                    ]).toList(),
                                    metadata: {
                                      'نوع التقرير': filter.reportType.titleArabic,
                                      'إجمالي الطلاب': '${rows.length}',
                                      'تاريخ الإصدار': DateTime.now().toString().split(' ')[0],
                                    },
                                    summaryText: 'ملاحظة: يحرم الطالب من دخول الاختبار النهائي في حال تجاوز نسبة الغياب 25% طبقاً للائحة الأكاديمية.',
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('معاينة وتصدير PDF', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getDebarmentColor(String status) {
    switch (status.toUpperCase()) {
      case 'DEBARRED':
        return AdminTheme.error;
      case 'WARNING':
        return AdminTheme.warning;
      case 'SAFE':
      default:
        return AdminTheme.success;
    }
  }

  Widget _buildSummaryBadge(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AdminTheme.spacingSM),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted), overflow: TextOverflow.ellipsis),
            Text(value, style: TextStyle(fontFamily: 'RobotoMono', fontSize: 16, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}
