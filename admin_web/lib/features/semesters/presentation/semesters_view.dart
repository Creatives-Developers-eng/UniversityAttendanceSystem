import 'dart:async';
import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'semester_form_dialog.dart';

class SemestersView extends StatefulWidget {
  const SemestersView({super.key});

  @override
  State<SemestersView> createState() => _SemestersViewState();
}

class _SemestersViewState extends State<SemestersView> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Mock Data
  List<Map<String, dynamic>> _semesters = [];
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _semesters = [
          {
            'id': '1',
            'academic_year_id': 'year-1',
            'academic_year_name': '2024-2025',
            'semester_type': 'FIRST',
            'is_active': false,
          },
          {
            'id': '2',
            'academic_year_id': 'year-1',
            'academic_year_name': '2024-2025',
            'semester_type': 'SECOND',
            'is_active': true,
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء تحميل الفصول الدراسية';
        _isLoading = false;
      });
    }
  }

  void _openSemesterDialog([Map<String, dynamic>? semester]) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SemesterFormDialog(
        initialData: semester,
        onSaved: (Map<String, dynamic> data) {
          setState(() {
            if (semester == null) {
              // Add
              final newSemester = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'academic_year_id': data['academic_year_id'],
                'academic_year_name': '2025-2026', // Mock resolution
                'semester_type': data['semester_type'],
                'is_active': data['is_active'] ?? false,
              };
              
              if (newSemester['is_active']) {
                for (var s in _semesters) {
                  s['is_active'] = false;
                }
              }
              
              _semesters.insert(0, newSemester);
            } else {
              // Edit
              final index = _semesters.indexWhere((s) => s['id'] == semester['id']);
              if (index != -1) {
                if (data['is_active'] == true) {
                  for (var s in _semesters) {
                    s['is_active'] = false;
                  }
                }
                
                _semesters[index] = {
                  ..._semesters[index],
                  'academic_year_id': data['academic_year_id'],
                  'semester_type': data['semester_type'],
                  'is_active': data['is_active'] ?? false,
                };
              }
            }
          });
        },
      ),
    );
  }

  void _deleteSemester(String id) {
    setState(() {
      _semesters.removeWhere((s) => s['id'] == id);
    });
  }

  String _getSemesterName(String type) {
    switch (type) {
      case 'FIRST':
        return 'الفصل الأول (خريف)';
      case 'SECOND':
        return 'الفصل الثاني (ربيع)';
      case 'SUMMER':
        return 'الفصل الصيفي';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AdminTheme.primary));
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
            const SizedBox(height: AdminTheme.spacingMD),
            Text(
              _errorMessage!,
              style: const TextStyle(fontSize: 16, color: AdminTheme.textPrimary),
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primary),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة الفصول الدراسية',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: AdminTheme.spacingXS),
                    Text(
                      'عرض وإدارة الفصول الدراسية وربطها بالسنوات الأكاديمية',
                      style: TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openSemesterDialog(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة فصل جديد'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: AdminTheme.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingXL),
          
          Expanded(
            child: _semesters.isEmpty
                ? _buildEmptyState()
                : Container(
                    decoration: BoxDecoration(
                      color: AdminTheme.surface,
                      borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      border: Border.all(color: AdminTheme.border),
                      boxShadow: AdminTheme.softShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      child: SizedBox(
                        width: double.infinity,
                        child: PaginatedDataTable(
                          header: null,
                          columns: const [
                            DataColumn(label: Text('نوع الفصل', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('السنة الدراسية', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          source: _SemesterDataSource(
                            semesters: _semesters,
                            getSemesterName: _getSemesterName,
                            onEdit: _openSemesterDialog,
                            onDelete: _deleteSemester,
                          ),
                          rowsPerPage: _semesters.length > 10 ? 10 : (_semesters.isEmpty ? 1 : _semesters.length),
                          showCheckboxColumn: false,
                          horizontalMargin: AdminTheme.spacingLG,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.date_range_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: AdminTheme.spacingMD),
          const Text(
            'لا توجد فصول دراسية',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXS),
          const Text(
            'قم بإضافة فصل دراسي جديد للبدء',
            style: TextStyle(color: AdminTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SemesterDataSource extends DataTableSource {
  final List<Map<String, dynamic>> semesters;
  final String Function(String) getSemesterName;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;

  _SemesterDataSource({
    required this.semesters,
    required this.getSemesterName,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= semesters.length) return null;
    final semester = semesters[index];
    final isActive = semester['is_active'] as bool;

    return DataRow(
      cells: [
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bookmark_rounded, size: 18, color: AdminTheme.primary),
              const SizedBox(width: AdminTheme.spacingSM),
              Text(
                getSemesterName(semester['semester_type']),
                style: const TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary),
              ),
            ],
          ),
        ),
        DataCell(
          Text(semester['academic_year_name'], style: const TextStyle(color: AdminTheme.textSecondary)),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isActive ? AdminTheme.success.withValues(alpha: 0.1) : AdminTheme.textSecondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isActive ? AdminTheme.success.withValues(alpha: 0.3) : AdminTheme.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? Icons.check_circle_rounded : Icons.history_rounded,
                  size: 14,
                  color: isActive ? AdminTheme.success : AdminTheme.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  isActive ? 'فصل حالي' : 'مؤرشف',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isActive ? AdminTheme.success : AdminTheme.textSecondary,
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
                onPressed: () => onEdit(semester),
                tooltip: 'تعديل',
                splashRadius: 20,
              ),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: AdminTheme.error, size: 20),
                onPressed: () => onDelete(semester['id']),
                tooltip: 'حذف',
                splashRadius: 20,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => semesters.length;

  @override
  int get selectedRowCount => 0;
}
