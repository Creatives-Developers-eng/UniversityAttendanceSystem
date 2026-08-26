import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../departments/models/department_model.dart';
import '../departments/services/departments_service.dart';
import 'models/course_model.dart';
import 'services/courses_service.dart';
import 'course_form_dialog.dart';

/// CoursesListView: Searchable & Filterable Academic Courses CRUD Management View
class CoursesListView extends StatefulWidget {
  final CoursesService? service;
  final DepartmentsService? departmentsService;

  const CoursesListView({
    super.key,
    this.service,
    this.departmentsService,
  });

  @override
  State<CoursesListView> createState() => _CoursesListViewState();
}

class _CoursesListViewState extends State<CoursesListView> {
  late final CoursesService _service;
  late final DepartmentsService _departmentsService;
  List<CourseModel> _courses = [];
  List<DepartmentModel> _departments = [];
  String? _selectedDeptFilter;
  int? _selectedLevelFilter;
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? CoursesService();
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
    await _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getCourses(
        searchQuery: _searchQuery,
        departmentId: _selectedDeptFilter,
        level: _selectedLevelFilter,
      );
      if (mounted) {
        setState(() {
          _courses = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات المقررات الدراسية';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDialog() async {
    showDialog(
      context: context,
      builder: (context) => CourseFormDialog(
        departmentsService: _departmentsService,
        onSave: (data) async {
          await _service.createCourse(data);
          await _loadCourses();
        },
      ),
    );
  }

  Future<void> _openEditDialog(CourseModel course) async {
    showDialog(
      context: context,
      builder: (context) => CourseFormDialog(
        course: course,
        departmentsService: _departmentsService,
        onSave: (data) async {
          await _service.updateCourse(course.id, data);
          await _loadCourses();
        },
      ),
    );
  }

  Future<void> _handleDelete(CourseModel course) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في حذف المقرر الدراسي "${course.name} (${course.code})"؟',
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
      await _service.deleteCourse(course.id);
      await _loadCourses();
    }
  }

  Future<void> _handleToggleStatus(CourseModel course, bool active) async {
    await _service.toggleStatus(course.id, active);
    await _loadCourses();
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
                    'إدارة المقررات الدراسية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'توصيف المقررات الأكاديمية وربطها بالأقسام والمستويات وساعات الحضور المعتمدة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                key: const Key('add_course_btn'),
                onPressed: _openAddDialog,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'إضافة مقرر دراسي',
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

          // Search & Filter Toolbar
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
                      key: const Key('search_course_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadCourses();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم المقرر أو رمزه أو اسمه بالإنجليزية...',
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
                  DropdownButton<String?>(
                    key: const Key('dept_filter_dropdown'),
                    value: _selectedDeptFilter,
                    hint: const Text('جميع الأقسام', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع الأقسام', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedDeptFilter = val);
                      _loadCourses();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  DropdownButton<int?>(
                    key: const Key('level_filter_dropdown'),
                    value: _selectedLevelFilter,
                    hint: const Text('جميع المستويات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع المستويات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 1, child: Text('المستوى 1', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 2, child: Text('المستوى 2', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 3, child: Text('المستوى 3', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 4, child: Text('المستوى 4', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 5, child: Text('المستوى 5', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedLevelFilter = val);
                      _loadCourses();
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
                      onPressed: _loadCourses,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_courses.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد مقررات دراسية مطابقة',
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
                    DataColumn(label: Text('كود المقرر', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('اسم المقرر', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('القسم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('المستوى', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الساعات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(_courses.length, (index) {
                    final course = _courses[index];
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
                              course.code,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.primary,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(course.name, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                              if (course.nameEn != null)
                                Text(
                                  course.nameEn!,
                                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted),
                                ),
                            ],
                          ),
                        ),
                        DataCell(Text(course.departmentName, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text('مستوى ${course.level}', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text('${course.creditHours} ساعات (${course.lectureHours}ن/${course.labHours}ع)', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(
                          InkWell(
                            onTap: () => _handleToggleStatus(course, !course.isActive),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: course.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                course.isActive ? 'نشط' : 'معطل',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: course.isActive ? AdminTheme.success : AdminTheme.neutral,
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
                                onPressed: () => _openEditDialog(course),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                tooltip: 'حذف',
                                onPressed: () => _handleDelete(course),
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
