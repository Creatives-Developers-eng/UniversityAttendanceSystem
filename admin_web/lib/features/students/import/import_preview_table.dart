import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import 'models/import_row_model.dart';

/// ImportPreviewTable: Pre-ingestion validation table with status indicators and error tooltips
class ImportPreviewTable extends StatefulWidget {
  final List<ImportStudentRow> rows;
  final ImportValidationSummary summary;

  const ImportPreviewTable({
    super.key,
    required this.rows,
    required this.summary,
  });

  @override
  State<ImportPreviewTable> createState() => _ImportPreviewTableState();
}

class _ImportPreviewTableState extends State<ImportPreviewTable> {
  String _filter = 'ALL'; // ALL, VALID, INVALID

  @override
  Widget build(BuildContext context) {
    final filteredRows = widget.rows.where((r) {
      if (_filter == 'VALID') return r.isValid;
      if (_filter == 'INVALID') return !r.isValid;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Summary Metric Badges
        Row(
          children: [
            _buildStatCard(
              title: 'إجمالي السجلات',
              value: '${widget.summary.totalRows}',
              color: AdminTheme.primary,
              icon: Icons.table_rows_rounded,
            ),
            const SizedBox(width: AdminTheme.spacingMD),
            _buildStatCard(
              title: 'سجلات صالحة ومطابقة',
              value: '${widget.summary.validRows}',
              color: AdminTheme.success,
              icon: Icons.check_circle_outline_rounded,
            ),
            const SizedBox(width: AdminTheme.spacingMD),
            _buildStatCard(
              title: 'سجلات غير صالحة',
              value: '${widget.summary.invalidRows}',
              color: widget.summary.invalidRows > 0 ? AdminTheme.error : AdminTheme.neutral,
              icon: Icons.error_outline_rounded,
            ),
            if (widget.summary.duplicateCount > 0) ...[
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard(
                title: 'تكرار في الملف',
                value: '${widget.summary.duplicateCount}',
                color: AdminTheme.warning,
                icon: Icons.copy_rounded,
              ),
            ],
          ],
        ),
        const SizedBox(height: AdminTheme.spacingMD),

        // 2. Filter Bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ChoiceChip(
                  label: Text('الكل (${widget.rows.length})', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                  selected: _filter == 'ALL',
                  selectedColor: AdminTheme.primary.withValues(alpha: 0.15),
                  onSelected: (val) => setState(() => _filter = 'ALL'),
                ),
                const SizedBox(width: AdminTheme.spacingSM),
                ChoiceChip(
                  label: Text('صالحة فقط (${widget.summary.validRows})', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.success)),
                  selected: _filter == 'VALID',
                  selectedColor: AdminTheme.successLight,
                  onSelected: (val) => setState(() => _filter = 'VALID'),
                ),
                const SizedBox(width: AdminTheme.spacingSM),
                ChoiceChip(
                  label: Text('أخطاء فقط (${widget.summary.invalidRows})', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.error)),
                  selected: _filter == 'INVALID',
                  selectedColor: AdminTheme.errorLight,
                  onSelected: (val) => setState(() => _filter = 'INVALID'),
                ),
              ],
            ),
            Text(
              'عرض ${filteredRows.length} من أصل ${widget.rows.length} سجل',
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AdminTheme.spacingSM),

        // 3. Data Preview Table
        Expanded(
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              side: const BorderSide(color: AdminTheme.border),
            ),
            child: SingleChildScrollView(
              primary: false,
              child: SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                  columns: const [
                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('#', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الرقم الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('اسم الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('البريد الإلكتروني', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('القسم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('المستوى', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('ملاحظات التحقق والأخطاء', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(filteredRows.length, (index) {
                    final row = filteredRows[index];
                    return DataRow(
                      color: WidgetStateProperty.resolveWith<Color?>((states) {
                        if (!row.isValid) return AdminTheme.errorLight.withValues(alpha: 0.25);
                        return null;
                      }),
                      cells: [
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: row.isValid ? AdminTheme.successLight : AdminTheme.errorLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  row.isValid ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                  size: 14,
                                  color: row.isValid ? AdminTheme.success : AdminTheme.error,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  row.isValid ? 'صالح' : 'خطأ',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: row.isValid ? AdminTheme.success : AdminTheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        DataCell(Text('${row.rowNumber}', style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted))),
                        DataCell(Text(row.studentNumber, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                        DataCell(Text(row.fullName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                        DataCell(Text(row.email, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                        DataCell(Text(row.departmentCode, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text('مستوى ${row.level}', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(
                          row.isValid
                              ? const Text('جاهز للاستيراد', style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.success, fontSize: 12))
                              : Wrap(
                                  spacing: 4,
                                  runSpacing: 2,
                                  children: row.validationErrors.map((e) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AdminTheme.error.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        e,
                                        style: const TextStyle(
                                          fontFamily: 'Cairo',
                                          color: AdminTheme.error,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  }).toList(),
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
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD, vertical: AdminTheme.spacingSM),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.15),
              radius: 16,
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: AdminTheme.spacingSM),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textSecondary)),
                Text(
                  value,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
