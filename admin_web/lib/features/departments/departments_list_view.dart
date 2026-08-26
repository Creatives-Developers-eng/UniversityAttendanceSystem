import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/department_model.dart';
import 'services/departments_service.dart';
import 'department_form_dialog.dart';

/// DepartmentsListView: Academic Departments CRUD Management View
class DepartmentsListView extends StatefulWidget {
  final DepartmentsService? service;

  const DepartmentsListView({
    super.key,
    this.service,
  });

  @override
  State<DepartmentsListView> createState() => _DepartmentsListViewState();
}

class _DepartmentsListViewState extends State<DepartmentsListView> {
  late final DepartmentsService _service;
  List<DepartmentModel> _departments = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  bool? _filterActive;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DepartmentsService();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getDepartments(
        searchQuery: _searchQuery,
        isActive: _filterActive,
      );
      if (mounted) {
        setState(() {
          _departments = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات الأقسام، يرجى إعادة المحاولة';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDialog() async {
    showDialog(
      context: context,
      builder: (context) => DepartmentFormDialog(
        onSave: (data) async {
          await _service.createDepartment(data);
          await _loadDepartments();
        },
      ),
    );
  }

  Future<void> _openEditDialog(DepartmentModel department) async {
    showDialog(
      context: context,
      builder: (context) => DepartmentFormDialog(
        department: department,
        onSave: (data) async {
          await _service.updateDepartment(department.id, data);
          await _loadDepartments();
        },
      ),
    );
  }

  Future<void> _handleDelete(DepartmentModel department) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل أنت متأكد من رغبتك في حذف قسم "${department.name}"؟',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteDepartment(department.id);
      await _loadDepartments();
    }
  }

  Future<void> _handleToggleStatus(DepartmentModel department, bool active) async {
    await _service.toggleStatus(department.id, active);
    await _loadDepartments();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Add Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إدارة الأقسام الأكاديمية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'عرض وإضافة وتعديل الأقسام العلمية وتعيين رؤساء الأقسام',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                key: const Key('add_department_btn'),
                onPressed: _openAddDialog,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'إضافة قسم جديد',
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),

          // Filters & Search Bar Card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
              side: const BorderSide(color: AdminTheme.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AdminTheme.spacingMD),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('search_department_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadDepartments();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث بالاسم أو الرمز...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        filled: true,
                        fillColor: AdminTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                          borderSide: const BorderSide(color: AdminTheme.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  DropdownButton<bool?>(
                    value: _filterActive,
                    hint: const Text('الحالة: الكل', style: TextStyle(fontFamily: 'Cairo')),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: true, child: Text('نشط فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: false, child: Text('معطل فقط', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _filterActive = val);
                      _loadDepartments();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Content Table / 5 States
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: CircularProgressIndicator(color: AdminTheme.primary),
              ),
            )
          else if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
                    const SizedBox(height: AdminTheme.spacingMD),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textSecondary),
                    ),
                    const SizedBox(height: AdminTheme.spacingSM),
                    ElevatedButton(
                      onPressed: _loadDepartments,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_departments.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد أقسام أكاديمية مطابقة',
                  style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted),
                ),
              ),
            )
          else
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                side: const BorderSide(color: AdminTheme.border),
              ),
              child: SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                  columns: const [
                    DataColumn(label: Text('الرمز', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('اسم القسم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الاسم بالإنجليزية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('رئيس القسم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الطلاب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الكادر', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(_departments.length, (index) {
                    final dept = _departments[index];
                    return DataRow(
                      cells: [
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AdminTheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              dept.code,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.primary,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(dept.name, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                        DataCell(Text(dept.nameEn ?? '—', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text(dept.headOfDepartment ?? 'غير محدد', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text('${dept.studentCount}', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text('${dept.teacherCount}', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(
                          InkWell(
                            onTap: () => _handleToggleStatus(dept, !dept.isActive),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: dept.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                dept.isActive ? 'نشط' : 'معطل',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: dept.isActive ? AdminTheme.success : AdminTheme.neutral,
                                ),
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: AdminTheme.primary),
                                tooltip: 'تعديل',
                                onPressed: () => _openEditDialog(dept),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                tooltip: 'حذف',
                                onPressed: () => _handleDelete(dept),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
