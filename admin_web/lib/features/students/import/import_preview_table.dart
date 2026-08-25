import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';

class ImportPreviewTable extends StatelessWidget {
  final List<List<dynamic>> csvData;

  const ImportPreviewTable({
    super.key,
    required this.csvData,
  });

  bool _hasError(List<dynamic> row) {
    // Basic validation: Check if Student Number (Column 0) or Name (Column 1) is empty
    if (row.isEmpty) return true;
    if (row.length < 2) return true;
    final String number = row[0].toString().trim();
    final String name = row[1].toString().trim();
    return number.isEmpty || name.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    if (csvData.isEmpty) {
      return const Center(child: Text('الملف فارغ'));
    }

    final headers = csvData.first.map((e) => e.toString()).toList();
    final rows = csvData.skip(1).toList();

    return Container(
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
        border: Border.all(color: AdminTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AdminTheme.primary.withValues(alpha: 0.05)),
          columns: headers.map((header) {
            return DataColumn(
              label: Text(
                header,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
              ),
            );
          }).toList(),
          rows: rows.map((row) {
            final hasError = _hasError(row);
            return DataRow(
              color: WidgetStateProperty.all(
                hasError ? AdminTheme.error.withValues(alpha: 0.1) : Colors.transparent,
              ),
              cells: row.map((cell) {
                return DataCell(
                  Text(
                    cell.toString(),
                    style: TextStyle(
                      color: hasError ? AdminTheme.error : AdminTheme.textPrimary,
                    ),
                  ),
                );
              }).toList(),
            );
          }).toList(),
        ),
      ),
    );
  }
}
