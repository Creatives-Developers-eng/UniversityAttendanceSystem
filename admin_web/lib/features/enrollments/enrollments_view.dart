import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import '../students/services/students_service.dart';
import 'batch_enroll_dialog.dart';
import 'models/enrollment_model.dart';
import 'services/enrollments_service.dart';

/// EnrollmentsView: Central Management of Student Section Enrollments, Rosters & Transfers
class EnrollmentsView extends StatefulWidget {
  final EnrollmentsService? service;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;
  final StudentsService? studentsService;

  const EnrollmentsView({
    super.key,
    this.service,
    this.coursesService,
    this.sectionsService,
    this.studentsService,
  });

  @override
  State<EnrollmentsView> createState() => _EnrollmentsViewState();
}

class _EnrollmentsViewState extends State<EnrollmentsView> {
  late final EnrollmentsService _service;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;
  late final StudentsService _studentsService;

  List<EnrollmentModel> _enrollments = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String _searchQuery = '';
  String? _selectedCourseFilter;
  String? _selectedSectionFilter;
  String? _selectedStatusFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? EnrollmentsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();
    _studentsService = widget.studentsService ?? StudentsService();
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
    await _loadEnrollments();
  }

  Future<void> _loadEnrollments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getEnrollments(
        searchQuery: _searchQuery,
        courseId: _selectedCourseFilter,
        sectionId: _selectedSectionFilter,
        status: _selectedStatusFilter,
      );
      if (mounted) {
        setState(() {
          _enrollments = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل كشوفات تسجيل الطلاب';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openBatchEnrollDialog() async {
    showDialog(
      context: context,
      builder: (context) => BatchEnrollDialog(
        service: _service,
        studentsService: _studentsService,
        coursesService: _coursesService,
        sectionsService: _sectionsService,
        preselectedSectionId: _selectedSectionFilter,
        onEnroll: ({
          required String sectionId,
          required String sectionName,
          required String courseId,
          required String courseCode,
          required String courseName,
          required List<Map<String, String>> selectedStudents,
        }) async {
          await _service.enrollBatchStudents(
            students: selectedStudents,
            sectionId: sectionId,
            sectionName: sectionName,
            courseId: courseId,
            courseCode: courseCode,
            courseName: courseName,
          );
          await _loadEnrollments();
        },
      ),
    );
  }

  Future<void> _handleTransfer(EnrollmentModel enrollment) async {
    String? targetSectionId = _sections.where((s) => s.id != enrollment.sectionId).firstOrNull?.id;

    final target = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
          title: const Text('نقل الطالب إلى شعبة أخرى', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('نقل الطالب: ${enrollment.studentName} (${enrollment.studentNumber})', style: const TextStyle(fontFamily: 'Cairo')),
              Text('الشعبة الحالية: ${enrollment.sectionName}', style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted)),
              const SizedBox(height: AdminTheme.spacingMD),
              const Text('الشعبة الجديدة المستهدفة:', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                key: const Key('transfer_target_section_dropdown'),
                isExpanded: true,
                initialValue: targetSectionId,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                ),
                items: _sections.where((s) => s.id != enrollment.sectionId).map((s) {
                  return DropdownMenuItem(value: s.id, child: Text(s.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)));
                }).toList(),
                onChanged: (val) => setStateDialog(() => targetSectionId = val),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            ElevatedButton(
              key: const Key('confirm_transfer_btn'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(targetSectionId),
              child: const Text('تأكيد النقل', style: TextStyle(fontFamily: 'Cairo')),
            ),
          ],
        ),
      ),
    );

    if (target != null) {
      final targetSection = _sections.firstWhere((s) => s.id == target);
      await _service.transferStudentSection(
        enrollmentId: enrollment.id,
        targetSectionId: target,
        targetSectionName: targetSection.name,
      );
      await _loadEnrollments();
    }
  }

  Future<void> _handleDrop(EnrollmentModel enrollment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد إسقاط / سحب التسجيل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في إسقاط تسجيل الطالب "${enrollment.studentName}" من ${enrollment.sectionName}؟',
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
            child: const Text('إسقاط التسجيل', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.dropStudentEnrollment(enrollment.id);
      await _loadEnrollments();
    }
  }

  void _exportRoster() {
    final csv = _service.exportRosterCsv(_enrollments);
    Clipboard.setData(ClipboardData(text: csv));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ كشف الشعبة بصيغة CSV إلى الحافظة بنجاح', style: TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AdminTheme.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Top Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة تسجيل وتوزيع الطلاب بالشعب',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'توزيع وتسجيل الطلاب في الشعب الدراسية ونقلهم وإدارة كشوفات الحضور الرسمية',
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    key: const Key('export_roster_btn'),
                    onPressed: _exportRoster,
                    icon: const Icon(Icons.file_download_outlined, size: 18),
                    label: const Text('تصدير الكشف', style: TextStyle(fontFamily: 'Cairo')),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  ElevatedButton.icon(
                    key: const Key('batch_enroll_btn'),
                    onPressed: _openBatchEnrollDialog,
                    icon: const Icon(Icons.group_add_rounded, size: 18),
                    label: const Text(
                      'تسجيل دفعة طلاب',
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
                      key: const Key('search_enrollments_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadEnrollments();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الطالب أو رقم القيد أو المقرر...',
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
                    key: const Key('course_filter_dropdown'),
                    value: _selectedCourseFilter,
                    hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCourseFilter = val);
                      _loadEnrollments();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Section Filter
                  DropdownButton<String?>(
                    key: const Key('section_filter_dropdown'),
                    value: _selectedSectionFilter,
                    hint: const Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._sections.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedSectionFilter = val);
                      _loadEnrollments();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Status Filter
                  DropdownButton<String?>(
                    key: const Key('status_filter_dropdown'),
                    value: _selectedStatusFilter,
                    hint: const Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'ACTIVE', child: Text('نشط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'DROPPED', child: Text('منسحب', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedStatusFilter = val);
                      _loadEnrollments();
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
                      onPressed: _loadEnrollments,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_enrollments.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد سجلات تسجيل مطابقة لمعايير التصفية',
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
                                    DataColumn(label: Text('رقم القيد', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('اسم الطالب والقسم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المقرر الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('العام والفصل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_enrollments.length, (index) {
                                    final enr = _enrollments[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Text(
                                            enr.studentNumber,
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
                                              Text(enr.studentName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                                              Text(enr.departmentName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(enr.courseName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(enr.courseCode, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.primary)),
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
                                              enr.sectionName,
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
                                          Text(
                                            '${enr.academicYear} • ${enr.semesterName}',
                                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: enr.isActive
                                                  ? AdminTheme.successLight
                                                  : enr.isDropped
                                                      ? AdminTheme.errorLight
                                                      : AdminTheme.neutralLight,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              enr.statusArabic,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: enr.isActive
                                                    ? AdminTheme.success
                                                    : enr.isDropped
                                                        ? AdminTheme.error
                                                        : AdminTheme.neutral,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.swap_horiz_rounded, size: 18, color: AdminTheme.primary),
                                                tooltip: 'نقل لشعبة أخرى',
                                                onPressed: () => _handleTransfer(enr),
                                              ),
                                              if (enr.isActive)
                                                IconButton(
                                                  icon: const Icon(Icons.person_remove_outlined, size: 18, color: AdminTheme.error),
                                                  tooltip: 'إسقاط التسجيل',
                                                  onPressed: () => _handleDrop(enr),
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
