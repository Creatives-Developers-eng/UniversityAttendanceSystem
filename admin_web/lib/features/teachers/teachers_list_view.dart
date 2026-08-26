import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../departments/models/department_model.dart';
import '../departments/services/departments_service.dart';
import 'models/teacher_model.dart';
import 'services/teachers_service.dart';
import 'teacher_form_dialog.dart';

/// TeachersListView: Searchable, Filterable Teaching Staff CRUD Management View
class TeachersListView extends StatefulWidget {
  final TeachersService? service;
  final DepartmentsService? departmentsService;

  const TeachersListView({
    super.key,
    this.service,
    this.departmentsService,
  });

  @override
  State<TeachersListView> createState() => _TeachersListViewState();
}

class _TeachersListViewState extends State<TeachersListView> {
  late final TeachersService _service;
  late final DepartmentsService _departmentsService;
  List<TeacherModel> _teachers = [];
  List<DepartmentModel> _departments = [];

  String _searchQuery = '';
  String? _selectedDepartmentFilter;
  String? _selectedTypeFilter;
  bool? _selectedStatusFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? TeachersService();
    _departmentsService = widget.departmentsService ?? DepartmentsService();
    _initData();
  }

  Future<void> _initData() async {
    final depts = await _departmentsService.getDepartments();
    if (mounted) {
      setState(() {
        _departments = depts;
      });
    }
    await _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getTeachers(
        searchQuery: _searchQuery,
        departmentId: _selectedDepartmentFilter,
        teacherType: _selectedTypeFilter,
        isActive: _selectedStatusFilter,
      );
      if (mounted) {
        setState(() {
          _teachers = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات الكادر التدريسي';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDialog() async {
    showDialog(
      context: context,
      builder: (context) => TeacherFormDialog(
        teachersService: _service,
        departmentsService: _departmentsService,
        onSave: (data) async {
          await _service.createTeacher(data);
          await _loadTeachers();
        },
      ),
    );
  }

  Future<void> _openEditDialog(TeacherModel teacher) async {
    showDialog(
      context: context,
      builder: (context) => TeacherFormDialog(
        teacher: teacher,
        teachersService: _service,
        departmentsService: _departmentsService,
        onSave: (data) async {
          await _service.updateTeacher(teacher.id, data);
          await _loadTeachers();
        },
      ),
    );
  }

  Future<void> _handleDelete(TeacherModel teacher) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في حذف حساب الأستاذ "${teacher.fullName} (${teacher.teacherNumber})"؟',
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
            child: const Text('حذف الحساب', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteTeacher(teacher.id);
      await _loadTeachers();
    }
  }

  Future<void> _handleToggleStatus(TeacherModel teacher, bool active) async {
    await _service.toggleTeacherStatus(teacher.id, active);
    await _loadTeachers();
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة الكادر التدريسي والأكاديمي',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'تنظيم بيانات أعضاء هيئة التدريس والمساعدين وتصنيفهم (نظري / عملي) وتعيين الأقسام',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              ElevatedButton.icon(
                key: const Key('add_teacher_btn'),
                onPressed: _openAddDialog,
                icon: const Icon(Icons.person_add_alt_rounded, size: 20),
                label: const Text(
                  'إضافة عضو هيئة تدريس',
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

          // Search & Filters Card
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
                    flex: 3,
                    child: TextField(
                      key: const Key('search_teacher_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadTeachers();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث بالاسم أو الرقم الوظيفي أو البريد...',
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

                  // Department Filter
                  DropdownButton<String?>(
                    key: const Key('teacher_dept_filter'),
                    value: _selectedDepartmentFilter,
                    hint: const Text('جميع الأقسام', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع الأقسام', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedDepartmentFilter = val);
                      _loadTeachers();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Teaching Type Filter
                  DropdownButton<String?>(
                    key: const Key('teacher_type_filter'),
                    value: _selectedTypeFilter,
                    hint: const Text('طبيعة التدريس', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'THEORETICAL', child: Text('نظري فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'PRACTICAL', child: Text('عملي فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'BOTH', child: Text('نظري وعملي', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedTypeFilter = val);
                      _loadTeachers();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Status Filter
                  DropdownButton<bool?>(
                    key: const Key('teacher_status_filter'),
                    value: _selectedStatusFilter,
                    hint: const Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: true, child: Text('نشط فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: false, child: Text('معطل فقط', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedStatusFilter = val);
                      _loadTeachers();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Data Table / States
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
                      onPressed: _loadTeachers,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_teachers.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا يوجد أعضاء هيئة تدريس مطابقين لمعايير البحث',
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
                    DataColumn(label: Text('الرقم الوظيفي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الاسم والدرجة العلمية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('القسم الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('طبيعة التدريس', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الشعب المكلف بها', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(_teachers.length, (index) {
                    final teacher = _teachers[index];
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            teacher.teacherNumber,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w700,
                              color: AdminTheme.primary,
                            ),
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(teacher.fullName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                              Text('${teacher.academicTitle} • ${teacher.email}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                            ],
                          ),
                        ),
                        DataCell(
                          Text(
                            teacher.departmentName,
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: teacher.teacherType == 'PRACTICAL'
                                  ? AdminTheme.secondary.withValues(alpha: 0.15)
                                  : teacher.teacherType == 'BOTH'
                                      ? AdminTheme.successLight
                                      : AdminTheme.primaryLight.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              teacher.teacherTypeArabic,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: teacher.teacherType == 'PRACTICAL'
                                    ? AdminTheme.secondary
                                    : teacher.teacherType == 'BOTH'
                                        ? AdminTheme.success
                                        : AdminTheme.primary,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${teacher.assignedSectionsCount} شعبة',
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                        DataCell(
                          InkWell(
                            onTap: () => _handleToggleStatus(teacher, !teacher.isActive),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: teacher.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                teacher.isActive ? 'نشط' : 'معطل',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: teacher.isActive ? AdminTheme.success : AdminTheme.neutral,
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
                                onPressed: () => _openEditDialog(teacher),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                tooltip: 'حذف',
                                onPressed: () => _handleDelete(teacher),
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
