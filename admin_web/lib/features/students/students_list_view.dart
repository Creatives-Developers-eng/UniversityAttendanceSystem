import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../departments/models/department_model.dart';
import '../departments/services/departments_service.dart';
import 'models/student_model.dart';
import 'services/students_service.dart';
import 'student_details_dialog.dart';

/// StudentsListView: Searchable, Filterable & Paginated Student Accounts Management
class StudentsListView extends StatefulWidget {
  final StudentsService? service;
  final DepartmentsService? departmentsService;

  const StudentsListView({
    super.key,
    this.service,
    this.departmentsService,
  });

  @override
  State<StudentsListView> createState() => _StudentsListViewState();
}

class _StudentsListViewState extends State<StudentsListView> {
  late final StudentsService _service;
  late final DepartmentsService _departmentsService;
  List<StudentModel> _students = [];
  List<DepartmentModel> _departments = [];

  String _searchQuery = '';
  String? _selectedDepartmentFilter;
  int? _selectedLevelFilter;
  bool? _selectedStatusFilter;

  int _currentPage = 1;
  static const int _pageSize = 10;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? StudentsService();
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
    await _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getStudents(
        searchQuery: _searchQuery,
        departmentId: _selectedDepartmentFilter,
        level: _selectedLevelFilter,
        isActive: _selectedStatusFilter,
        page: _currentPage,
        limit: _pageSize,
      );

      if (mounted) {
        setState(() {
          _students = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات الطلاب';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDialog() async {
    showDialog(
      context: context,
      builder: (context) => StudentDetailsDialog(
        studentsService: _service,
        departmentsService: _departmentsService,
        onSave: (data) async {
          await _service.createStudent(data);
          await _loadStudents();
        },
      ),
    );
  }

  Future<void> _openDetailsDialog(StudentModel student) async {
    showDialog(
      context: context,
      builder: (context) => StudentDetailsDialog(
        student: student,
        studentsService: _service,
        departmentsService: _departmentsService,
        onSave: (data) async {
          await _service.updateStudent(student.id, data);
          await _loadStudents();
        },
        onSecurityActionCompleted: () => _loadStudents(),
      ),
    );
  }

  Future<void> _handleDelete(StudentModel student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في حذف حساب الطالب "${student.fullName} (${student.studentNumber})"؟',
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
      await _service.deleteStudent(student.id);
      await _loadStudents();
    }
  }

  Future<void> _handleQuickResetDevice(StudentModel student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('فك اقتران الجهاز', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل تريد فك اقتران الجهاز (${student.boundDeviceName ?? "الجهاز الحالي"}) للطالب "${student.fullName}" والسماح له بربط جهاز جديد؟',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.warning,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('تأكيد فك الاقتران', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.resetStudentDevice(student.id);
      await _loadStudents();
    }
  }

  Future<void> _handleToggleStatus(StudentModel student, bool active) async {
    await _service.toggleStudentStatus(student.id, active);
    await _loadStudents();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Add Student Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة حسابات الطلاب',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'استعراض حسابات الطلاب وتعديل بياناتهم الأكاديمية وإدارة اقتران الأجهزة والبصمات الحيوية',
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
                key: const Key('add_student_btn'),
                onPressed: _openAddDialog,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                label: const Text(
                  'تسجيل طالب جديد',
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
                      key: const Key('search_student_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadStudents();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث بالاسم الرباعي أو الرقم الأكاديمي أو البريد...',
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
                    key: const Key('department_filter_dropdown'),
                    value: _selectedDepartmentFilter,
                    hint: const Text('جميع الأقسام', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع الأقسام', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedDepartmentFilter = val);
                      _loadStudents();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Level Filter
                  DropdownButton<int?>(
                    key: const Key('level_filter_dropdown'),
                    value: _selectedLevelFilter,
                    hint: const Text('جميع المستويات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع المستويات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 1, child: Text('مستوى 1', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 2, child: Text('مستوى 2', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 3, child: Text('مستوى 3', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 4, child: Text('مستوى 4', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 5, child: Text('مستوى 5', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedLevelFilter = val);
                      _loadStudents();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Status Filter
                  DropdownButton<bool?>(
                    key: const Key('status_filter_dropdown'),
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
                      _loadStudents();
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
                      onPressed: _loadStudents,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_students.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا يوجد طلاب مطابقين لمعايير البحث',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    primary: false,
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                      columns: const [
                        DataColumn(label: Text('الرقم الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                        DataColumn(label: Text('اسم الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                        DataColumn(label: Text('القسم والمستوى', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                        DataColumn(label: Text('الجهاز المقترن', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                        DataColumn(label: Text('البصمة الحيوية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                        DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                        DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                      ],
                      rows: List.generate(_students.length, (index) {
                        final student = _students[index];
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                student.studentNumber,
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
                                  Text(student.fullName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                  Text(student.email, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                                ],
                              ),
                            ),
                            DataCell(
                              Text(
                                '${student.departmentName} - ${student.levelArabic}',
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: student.hasBoundDevice ? AdminTheme.primaryLight.withValues(alpha: 0.15) : AdminTheme.neutralLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      student.hasBoundDevice ? Icons.phone_android_rounded : Icons.phonelink_erase_rounded,
                                      size: 14,
                                      color: student.hasBoundDevice ? AdminTheme.primary : AdminTheme.neutral,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      student.hasBoundDevice ? (student.boundDeviceName ?? 'مقترن') : 'غير مقترن',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: student.hasBoundDevice ? AdminTheme.primary : AdminTheme.neutral,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: student.hasBiometricTemplate ? AdminTheme.successLight : AdminTheme.neutralLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      student.hasBiometricTemplate ? Icons.fingerprint_rounded : Icons.fingerprint_outlined,
                                      size: 14,
                                      color: student.hasBiometricTemplate ? AdminTheme.success : AdminTheme.neutral,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      student.hasBiometricTemplate ? 'مسجلة' : 'غير مسجلة',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: student.hasBiometricTemplate ? AdminTheme.success : AdminTheme.neutral,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(
                              InkWell(
                                onTap: () => _handleToggleStatus(student, !student.isActive),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: student.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    student.isActive ? 'نشط' : 'معطل',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: student.isActive ? AdminTheme.success : AdminTheme.neutral,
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
                                    icon: const Icon(Icons.manage_accounts_outlined, size: 18, color: AdminTheme.primary),
                                    tooltip: 'الملف والأمان',
                                    onPressed: () => _openDetailsDialog(student),
                                  ),
                                  if (student.hasBoundDevice)
                                    IconButton(
                                      icon: const Icon(Icons.link_off_rounded, size: 18, color: AdminTheme.warning),
                                      tooltip: 'فك ارتباط الجهاز',
                                      onPressed: () => _handleQuickResetDevice(student),
                                    ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                    tooltip: 'حذف',
                                    onPressed: () => _handleDelete(student),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                  // Pagination Bar
                  Padding(
                    padding: const EdgeInsets.all(AdminTheme.spacingSM),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'إجمالي الطلاب المعروضين: ${_students.length}',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_right_rounded),
                              onPressed: _currentPage > 1
                                  ? () {
                                      setState(() => _currentPage--);
                                      _loadStudents();
                                    }
                                  : null,
                            ),
                            Text('صفحة $_currentPage', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600)),
                            IconButton(
                              icon: const Icon(Icons.chevron_left_rounded),
                              onPressed: _students.length >= _pageSize
                                  ? () {
                                      setState(() => _currentPage++);
                                      _loadStudents();
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
