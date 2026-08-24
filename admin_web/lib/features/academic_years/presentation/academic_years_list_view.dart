import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import 'academic_year_form_dialog.dart';

// Mock Data Source for PaginatedDataTable
class _AcademicYearDataSource extends DataTableSource {
  final List<Map<String, dynamic>> _academicYears;
  final BuildContext context;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String, bool) onToggleStatus;

  _AcademicYearDataSource(this.context, this._academicYears, this.onEdit, this.onToggleStatus);

  @override
  DataRow getRow(int index) {
    if (index >= _academicYears.length) return const DataRow(cells: []);
    final year = _academicYears[index];
    final bool isCurrent = year['is_current'] ?? false;
    
    final startDate = year['start_date'] != null ? _formatDate(year['start_date']) : '';
    final endDate = year['end_date'] != null ? _formatDate(year['end_date']) : '';

    return DataRow(
      cells: [
        DataCell(
          Text(
            year['year_name'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
          ),
        ),
        DataCell(Text(startDate, style: const TextStyle(color: AdminTheme.textSecondary))),
        DataCell(Text(endDate, style: const TextStyle(color: AdminTheme.textSecondary))),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isCurrent
                  ? AdminTheme.accentEmerald.withValues(alpha: 0.1)
                  : AdminTheme.textSecondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isCurrent ? Icons.star_rounded : Icons.history_rounded,
                  size: 14,
                  color: isCurrent ? AdminTheme.accentEmerald : AdminTheme.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  isCurrent ? 'حالية' : 'أرشيف',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isCurrent ? AdminTheme.accentEmerald : AdminTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: AdminTheme.primary, size: 20),
                tooltip: 'تعديل',
                onPressed: () => onEdit(year),
                splashRadius: 20,
              ),
              Switch(
                value: isCurrent,
                onChanged: (val) => onToggleStatus(year['id'], val),
                activeTrackColor: AdminTheme.accentEmerald,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(dynamic date) {
    if (date is DateTime) {
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
    return date.toString();
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _academicYears.length;

  @override
  int get selectedRowCount => 0;
}

class AcademicYearsListView extends StatefulWidget {
  const AcademicYearsListView({super.key});

  @override
  State<AcademicYearsListView> createState() => _AcademicYearsListViewState();
}

class _AcademicYearsListViewState extends State<AcademicYearsListView> {
  // Simulating 5 System States
  bool _isLoading = true;
  bool _hasError = false;
  
  List<Map<String, dynamic>> _academicYears = [];

  @override
  void initState() {
    super.initState();
    _fetchAcademicYears();
  }

  Future<void> _fetchAcademicYears() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Mock API Delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Simulating a successful fetch
      setState(() {
        _academicYears = [
          {
            'id': '1', 
            'year_name': '2023-2024', 
            'start_date': DateTime(2023, 9, 1), 
            'end_date': DateTime(2024, 6, 30), 
            'is_current': false
          },
          {
            'id': '2', 
            'year_name': '2024-2025', 
            'start_date': DateTime(2024, 9, 1), 
            'end_date': DateTime(2025, 6, 30), 
            'is_current': true
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _openAddEditDialog([Map<String, dynamic>? year]) async {
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AcademicYearFormDialog(initialData: year),
    );

    if (result != null) {
      // Handle addition or modification
      setState(() {
        bool setAsCurrent = result['is_current'] == true;
        
        // Logical rule: If this new/edited year is set as current, all others must be false
        if (setAsCurrent) {
          for (var y in _academicYears) {
            y['is_current'] = false;
          }
        }

        if (year == null) {
          // Add new
          _academicYears.insert(0, {
            'id': DateTime.now().toString(),
            'year_name': result['year_name'],
            'start_date': result['start_date'],
            'end_date': result['end_date'],
            'is_current': setAsCurrent,
          });
        } else {
          // Edit existing
          final index = _academicYears.indexWhere((y) => y['id'] == year['id']);
          if (index != -1) {
            _academicYears[index] = {
              ..._academicYears[index],
              'year_name': result['year_name'],
              'start_date': result['start_date'],
              'end_date': result['end_date'],
              'is_current': setAsCurrent,
            };
          }
        }
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(year == null ? 'تم إضافة السنة الدراسية بنجاح' : 'تم تعديل السنة الدراسية بنجاح'),
            backgroundColor: AdminTheme.accentEmerald,
          ),
        );
      }
    }
  }

  void _toggleStatus(String id, bool val) {
    setState(() {
      // Logical rule: only one current year is allowed
      if (val == true) {
        for (var y in _academicYears) {
          y['is_current'] = false;
        }
      }
      
      final index = _academicYears.indexWhere((y) => y['id'] == id);
      if (index != -1) {
        _academicYears[index]['is_current'] = val;
      }
    });
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: AdminTheme.primary),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, size: 64, color: AdminTheme.error.withValues(alpha: 0.5)),
          const SizedBox(height: AdminTheme.spacingMD),
          const Text(
            'حدث خطأ أثناء جلب السنوات الدراسية',
            style: TextStyle(fontSize: 18, color: AdminTheme.textPrimary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AdminTheme.spacingSM),
          ElevatedButton.icon(
            onPressed: _fetchAcademicYears,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primary),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.3)),
          const SizedBox(height: AdminTheme.spacingMD),
          const Text(
            'لا توجد سنوات دراسية مسجلة',
            style: TextStyle(fontSize: 18, color: AdminTheme.textSecondary),
          ),
          const SizedBox(height: AdminTheme.spacingMD),
          ElevatedButton.icon(
            onPressed: () => _openAddEditDialog(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة أول سنة دراسية'),
            style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primary),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildLoadingState();
    if (_hasError) return _buildErrorState();
    if (_academicYears.isEmpty) return _buildEmptyState();

    final dataSource = _AcademicYearDataSource(
      context,
      _academicYears,
      (year) => _openAddEditDialog(year),
      _toggleStatus,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'السنوات الدراسية',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'إدارة الأعوام الأكاديمية ותحديد السنة الحالية',
                      style: TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openAddEditDialog(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة سنة دراسية'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingXL),

          // Data Table Section
          SizedBox(
            width: double.infinity,
            child: Theme(
              data: Theme.of(context).copyWith(
                cardTheme: CardThemeData(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                    side: const BorderSide(color: AdminTheme.border, width: 1),
                  ),
                ),
              ),
              child: PaginatedDataTable(
                header: const Text(
                  'قائمة السنوات الدراسية',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                rowsPerPage: _academicYears.length > 10 ? 10 : (_academicYears.isEmpty ? 1 : _academicYears.length),
                columnSpacing: 24,
                horizontalMargin: 24,
                columns: const [
                  DataColumn(label: Text('المسمى الأكاديمي', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('تاريخ البداية', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('تاريخ النهاية', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                source: dataSource,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
