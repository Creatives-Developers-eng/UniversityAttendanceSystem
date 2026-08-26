import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import '../teachers/services/teachers_service.dart';
import 'assign_teacher_dialog.dart';
import 'models/teacher_assignment_model.dart';
import 'services/teacher_assignments_service.dart';

/// TeacherAssignmentsView: Central Management of Teaching Staff Section Assignments & Academic Loads
class TeacherAssignmentsView extends StatefulWidget {
  final TeacherAssignmentsService? service;
  final TeachersService? teachersService;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;

  const TeacherAssignmentsView({
    super.key,
    this.service,
    this.teachersService,
    this.coursesService,
    this.sectionsService,
  });

  @override
  State<TeacherAssignmentsView> createState() => _TeacherAssignmentsViewState();
}

class _TeacherAssignmentsViewState extends State<TeacherAssignmentsView> {
  late final TeacherAssignmentsService _service;
  late final TeachersService _teachersService;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<TeacherAssignmentModel> _assignments = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String _searchQuery = '';
  String? _selectedCourseFilter;
  String? _selectedSectionFilter;
  String? _selectedRoleFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? TeacherAssignmentsService();
    _teachersService = widget.teachersService ?? TeachersService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();
    _initData();
  }

  Future<void> _initData() async {
    final courses = await _coursesService.getCourses();
    final sections = await _sectionsService.getSections();
    if (mounted) {
      setState(() {
        _courses = courses;
        _sections = sections;
      });
    }
    await _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getAssignments(
        searchQuery: _searchQuery,
        courseId: _selectedCourseFilter,
        sectionId: _selectedSectionFilter,
        teachingRole: _selectedRoleFilter,
      );
      if (mounted) {
        setState(() {
          _assignments = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل قائمة تكليفات التدريس';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAssignDialog() async {
    showDialog(
      context: context,
      builder: (context) => AssignTeacherDialog(
        service: _service,
        teachersService: _teachersService,
        coursesService: _coursesService,
        sectionsService: _sectionsService,
        onSave: (data) async {
          await _service.assignTeacherToSection(data);
          await _loadAssignments();
        },
      ),
    );
  }

  Future<void> _openEditDialog(TeacherAssignmentModel assignment) async {
    showDialog(
      context: context,
      builder: (context) => AssignTeacherDialog(
        assignment: assignment,
        service: _service,
        teachersService: _teachersService,
        coursesService: _coursesService,
        sectionsService: _sectionsService,
        onSave: (data) async {
          await _service.updateAssignment(assignment.id, data);
          await _loadAssignments();
        },
      ),
    );
  }

  Future<void> _handleDelete(TeacherAssignmentModel assignment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد إلغاء التكليف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل أنت متأكد من رغبتك في إلغاء تكليف "${assignment.teacherName}" لـ ${assignment.sectionName}؟',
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
            child: const Text('إلغاء التكليف', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteAssignment(assignment.id);
      await _loadAssignments();
    }
  }

  Future<void> _handleToggleStatus(TeacherAssignmentModel assignment, bool active) async {
    await _service.toggleAssignmentStatus(assignment.id, active);
    await _loadAssignments();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Assign Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة تكليفات وأنصبة الأساتذة (Teacher Assignments)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'إسناد المقررات والشعب لأعضاء هيئة التدريس والمساعدين وتحديد دور كل أستاذ',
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
                key: const Key('add_assignment_btn'),
                onPressed: _openAssignDialog,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                label: const Text(
                  'إسناد شعبة جديدة',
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
                      key: const Key('search_assignments_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadAssignments();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الأستاذ أو الرقم الوظيفي أو المقرر...',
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

                  // Course Filter
                  DropdownButton<String?>(
                    key: const Key('assignment_course_filter'),
                    value: _selectedCourseFilter,
                    hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCourseFilter = val);
                      _loadAssignments();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Section Filter
                  DropdownButton<String?>(
                    key: const Key('assignment_section_filter'),
                    value: _selectedSectionFilter,
                    hint: const Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._sections.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedSectionFilter = val);
                      _loadAssignments();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Role Filter
                  DropdownButton<String?>(
                    key: const Key('assignment_role_filter'),
                    value: _selectedRoleFilter,
                    hint: const Text('الدور التدريسي', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'PRIMARY', child: Text('أستاذ رئيسي', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'ASSISTANT', child: Text('معيد / عملي', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'CO_LECTURER', child: Text('محاضر مشارك', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedRoleFilter = val);
                      _loadAssignments();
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
                      onPressed: _loadAssignments,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_assignments.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد تكليفات تدريس مطابقة لمعايير البحث',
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
                                    DataColumn(label: Text('عضو هيئة التدريس', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المقرر الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الشعبة المكلف بها', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الدور في الشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الفصل والعام', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_assignments.length, (index) {
                                    final a = _assignments[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(a.teacherName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                                              Text('${a.academicTitle} • ${a.teacherNumber}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(a.courseName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(a.courseCode, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.primary)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AdminTheme.primaryLight.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              a.sectionName,
                                              style: const TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: AdminTheme.primaryDark,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: a.isAssistant
                                                      ? AdminTheme.secondary.withValues(alpha: 0.15)
                                                      : AdminTheme.primaryLight.withValues(alpha: 0.15),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  a.teachingRoleArabic,
                                                  style: TextStyle(
                                                    fontFamily: 'Cairo',
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: a.isAssistant ? AdminTheme.secondary : AdminTheme.primaryDark,
                                                  ),
                                                ),
                                              ),
                                              if (a.isCoordinator) ...[
                                                const SizedBox(width: 4),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AdminTheme.successLight,
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: const Text(
                                                    'منسق',
                                                    style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: AdminTheme.success),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Text('${a.academicYear} • ${a.semesterName}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                                        ),
                                        DataCell(
                                          InkWell(
                                            onTap: () => _handleToggleStatus(a, !a.isActive),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: a.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                a.isActive ? 'مفعل' : 'موقف',
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: a.isActive ? AdminTheme.success : AdminTheme.neutral,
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
                                                tooltip: 'تعديل التكليف',
                                                onPressed: () => _openEditDialog(a),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                                tooltip: 'إلغاء التكليف',
                                                onPressed: () => _handleDelete(a),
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
