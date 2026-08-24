import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import 'department_form_dialog.dart';

// Mock Data Source for PaginatedDataTable
class _DepartmentDataSource extends DataTableSource {
  final List<Map<String, dynamic>> _departments;
  final BuildContext context;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String, bool) onToggleStatus;

  _DepartmentDataSource(this.context, this._departments, this.onEdit, this.onToggleStatus);

  @override
  DataRow getRow(int index) {
    if (index >= _departments.length) return const DataRow(cells: []);
    final dept = _departments[index];
    final bool isActive = dept['is_active'] ?? true;

    return DataRow(
      cells: [
        DataCell(
          Text(
            dept['code'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
          ),
        ),
        DataCell(Text(dept['name'] ?? '', style: const TextStyle(color: AdminTheme.textSecondary))),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isActive
                  ? AdminTheme.accentEmerald.withValues(alpha: 0.1)
                  : AdminTheme.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  size: 14,
                  color: isActive ? AdminTheme.accentEmerald : AdminTheme.error,
                ),
                const SizedBox(width: 6),
                Text(
                  isActive ? 'نشط' : 'معطل',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isActive ? AdminTheme.accentEmerald : AdminTheme.error,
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
                onPressed: () => onEdit(dept),
                splashRadius: 20,
              ),
              Switch(
                value: isActive,
                onChanged: (val) => onToggleStatus(dept['id'], val),
                activeTrackColor: AdminTheme.accentEmerald,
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
  int get rowCount => _departments.length;

  @override
  int get selectedRowCount => 0;
}

class DepartmentsListView extends StatefulWidget {
  const DepartmentsListView({super.key});

  @override
  State<DepartmentsListView> createState() => _DepartmentsListViewState();
}

class _DepartmentsListViewState extends State<DepartmentsListView> {
  // Simulating 5 System States
  bool _isLoading = true;
  bool _hasError = false;
  
  List<Map<String, dynamic>> _departments = [];

  @override
  void initState() {
    super.initState();
    _fetchDepartments();
  }

  Future<void> _fetchDepartments() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Mock API Delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Simulating a successful fetch
      setState(() {
        _departments = [
          {'id': '1', 'code': 'CS', 'name': 'علوم الحاسوب', 'is_active': true},
          {'id': '2', 'code': 'IT', 'name': 'تقنية المعلومات', 'is_active': true},
          {'id': '3', 'code': 'IS', 'name': 'نظم المعلومات', 'is_active': false},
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

  void _openAddEditDialog([Map<String, dynamic>? dept]) async {
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DepartmentFormDialog(initialData: dept),
    );

    if (result != null) {
      // Handle addition or modification
      setState(() {
        if (dept == null) {
          // Add new
          _departments.insert(0, {
            'id': DateTime.now().toString(),
            'code': result['code'],
            'name': result['name'],
            'is_active': result['is_active'],
          });
        } else {
          // Edit existing
          final index = _departments.indexWhere((d) => d['id'] == dept['id']);
          if (index != -1) {
            _departments[index] = {
              ..._departments[index],
              'code': result['code'],
              'name': result['name'],
            };
          }
        }
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(dept == null ? 'تم إضافة القسم بنجاح' : 'تم تعديل القسم بنجاح'),
            backgroundColor: AdminTheme.accentEmerald,
          ),
        );
      }
    }
  }

  void _toggleStatus(String id, bool val) {
    setState(() {
      final index = _departments.indexWhere((d) => d['id'] == id);
      if (index != -1) {
        _departments[index]['is_active'] = val;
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
            'حدث خطأ أثناء الاتصال بالخادم',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
          ),
          const SizedBox(height: AdminTheme.spacingMD),
          ElevatedButton.icon(
            onPressed: _fetchDepartments,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primary,
              foregroundColor: Colors.white,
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
          Icon(Icons.folder_off_rounded, size: 64, color: AdminTheme.textMuted.withValues(alpha: 0.5)),
          const SizedBox(height: AdminTheme.spacingMD),
          const Text(
            'لا توجد أقسام أكاديمية مسجلة بعد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
          ),
          const SizedBox(height: AdminTheme.spacingLG),
          ElevatedButton.icon(
            onPressed: () => _openAddEditDialog(),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('إضافة أول قسم'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessState() {
    final source = _DepartmentDataSource(context, _departments, _openAddEditDialog, _toggleStatus);
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'إدارة الأقسام الأكاديمية',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AdminTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              ElevatedButton.icon(
                onPressed: () => _openAddEditDialog(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('إضافة قسم'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),
          
          // Data Table
          Theme(
            data: Theme.of(context).copyWith(
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                  side: const BorderSide(color: AdminTheme.border),
                ),
                color: AdminTheme.surface,
              ),
            ),
            child: PaginatedDataTable(
              source: source,
              columns: const [
                DataColumn(label: Text('الكود', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('اسم القسم', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              columnSpacing: 50,
              horizontalMargin: 30,
              rowsPerPage: _departments.length > 10 ? 10 : (_departments.isEmpty ? 1 : _departments.length),
              showCheckboxColumn: false,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    
    if (_isLoading) {
      content = _buildLoadingState();
    } else if (_hasError) {
      content = _buildErrorState();
    } else if (_departments.isEmpty) {
      content = _buildEmptyState();
    } else {
      content = _buildSuccessState();
    }

    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: content,
    );
  }
}
