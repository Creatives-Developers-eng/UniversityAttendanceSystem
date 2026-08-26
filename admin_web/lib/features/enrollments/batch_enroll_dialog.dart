import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import '../students/models/student_model.dart';
import '../students/services/students_service.dart';
import 'services/enrollments_service.dart';

/// BatchEnrollDialog: Dual-list and multi-select modal for enrolling cohorts of students into sections
class BatchEnrollDialog extends StatefulWidget {
  final EnrollmentsService? service;
  final StudentsService? studentsService;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;
  final String? preselectedSectionId;
  final Future<void> Function({
    required String sectionId,
    required String sectionName,
    required String courseId,
    required String courseCode,
    required String courseName,
    required List<Map<String, String>> selectedStudents,
  }) onEnroll;

  const BatchEnrollDialog({
    super.key,
    this.service,
    this.studentsService,
    this.coursesService,
    this.sectionsService,
    this.preselectedSectionId,
    required this.onEnroll,
  });

  @override
  State<BatchEnrollDialog> createState() => _BatchEnrollDialogState();
}

class _BatchEnrollDialogState extends State<BatchEnrollDialog> {
  late final StudentsService _studentsService;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<StudentModel> _availableStudents = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String? _selectedCourseId;
  String? _selectedSectionId;
  final Set<String> _selectedStudentIds = {};
  String _studentSearchQuery = '';

  bool _isLoading = true;
  bool _isEnrolling = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _studentsService = widget.studentsService ?? StudentsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();
    _selectedSectionId = widget.preselectedSectionId;
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final students = await _studentsService.getStudents();
      final courses = await _coursesService.getCourses();
      final sections = await _sectionsService.getSections();

      if (mounted) {
        setState(() {
          _availableStudents = students;
          _courses = courses;
          _sections = sections;

          if (_courses.isNotEmpty && _selectedCourseId == null) {
            _selectedCourseId = _courses.first.id;
          }
          if (_sections.isNotEmpty && _selectedSectionId == null) {
            _selectedSectionId = _sections.first.id;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات الطلاب والشعب';
          _isLoading = false;
        });
      }
    }
  }

  List<StudentModel> get _filteredStudents {
    if (_studentSearchQuery.isEmpty) return _availableStudents;
    final q = _studentSearchQuery.toLowerCase();
    return _availableStudents.where((s) {
      return s.fullName.toLowerCase().contains(q) ||
          s.studentNumber.toLowerCase().contains(q) ||
          s.departmentName.toLowerCase().contains(q);
    }).toList();
  }

  void _toggleSelectAll() {
    setState(() {
      final filtered = _filteredStudents;
      if (_selectedStudentIds.length == filtered.length) {
        _selectedStudentIds.clear();
      } else {
        _selectedStudentIds.addAll(filtered.map((s) => s.id));
      }
    });
  }

  Future<void> _handleEnroll() async {
    if (_selectedSectionId == null) {
      setState(() => _errorMessage = 'يرجى اختيار الشعبة المراد التسجيل فيها');
      return;
    }
    if (_selectedStudentIds.isEmpty) {
      setState(() => _errorMessage = 'يرجى اختيار طالب واحد على الأقل');
      return;
    }

    setState(() {
      _isEnrolling = true;
      _errorMessage = null;
    });

    try {
      final section = _sections.firstWhere((s) => s.id == _selectedSectionId);
      final course = _courses.firstWhere(
        (c) => c.id == section.courseId || c.id == _selectedCourseId,
        orElse: () => const CourseModel(
          id: 'crs-01',
          code: 'CS401',
          name: 'هندسة البرمجيات المتقدمة',
          departmentId: 'dept-01',
          departmentName: 'علوم الحاسوب',
        ),
      );

      final selectedList = _availableStudents
          .where((s) => _selectedStudentIds.contains(s.id))
          .map((s) => {
                'id': s.id,
                'studentNumber': s.studentNumber,
                'fullName': s.fullName,
                'departmentName': s.departmentName,
              })
          .toList();

      await widget.onEnroll(
        sectionId: section.id,
        sectionName: section.name,
        courseId: course.id,
        courseCode: course.code,
        courseName: course.name,
        selectedStudents: selectedList,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isEnrolling = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentSection = _sections.where((s) => s.id == _selectedSectionId).firstOrNull;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800, maxHeight: 720),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                        foregroundColor: AdminTheme.primary,
                        radius: 20,
                        child: const Icon(Icons.group_add_rounded, size: 22),
                      ),
                      const SizedBox(width: AdminTheme.spacingMD),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تسجيل الطلاب في الشعبة الدراسية (Batch Enroll)',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'اختيار الطلاب وإدراجهم في كشف الشعبة دفعة واحدة',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AdminTheme.spacingSM),

            // Error Banner
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: AdminTheme.spacingMD),
                padding: const EdgeInsets.all(AdminTheme.spacingSM),
                decoration: BoxDecoration(
                  color: AdminTheme.errorLight,
                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    color: AdminTheme.error,
                    fontSize: 12,
                  ),
                ),
              ),

            // Section Target Selector & Capacity Info
            Container(
              padding: const EdgeInsets.all(AdminTheme.spacingMD),
              decoration: BoxDecoration(
                color: AdminTheme.background,
                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                border: Border.all(color: AdminTheme.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('الشعبة المستهدفة *', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        DropdownButtonFormField<String>(
                          key: const Key('target_section_dropdown'),
                          isExpanded: true,
                          initialValue: _selectedSectionId,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            ),
                          ),
                          items: _sections.map((s) {
                            return DropdownMenuItem(
                              value: s.id,
                              child: Text('${s.name} (${s.courseName})', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedSectionId = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingLG),
                  if (currentSection != null)
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('السعة والاستيعاب:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textMuted)),
                          const SizedBox(height: 4),
                          Text(
                            '${currentSection.enrolledCount} / ${currentSection.capacity} طالب',
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: AdminTheme.primary),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),

            // Student Search & Selection Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('search_students_to_enroll'),
                    onChanged: (val) => setState(() => _studentSearchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'البحث عن طالب بالاسم أو الرقم الجامعي...',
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
                OutlinedButton.icon(
                  key: const Key('toggle_select_all_btn'),
                  onPressed: _toggleSelectAll,
                  icon: Icon(
                    _selectedStudentIds.length == _filteredStudents.length && _filteredStudents.isNotEmpty
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 18,
                  ),
                  label: Text(
                    _selectedStudentIds.length == _filteredStudents.length && _filteredStudents.isNotEmpty
                        ? 'إلغاء تحديد الكل'
                        : 'تحديد الكل (${_filteredStudents.length})',
                    style: const TextStyle(fontFamily: 'Cairo'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingSM),

            // Students List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AdminTheme.primary))
                  : _filteredStudents.isEmpty
                      ? const Center(
                          child: Text('لا يوجد طلاب متاحين للتسجيل', style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted)),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: AdminTheme.border),
                            borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                          ),
                          child: ListView.separated(
                            itemCount: _filteredStudents.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final student = _filteredStudents[index];
                              final isSelected = _selectedStudentIds.contains(student.id);

                              return CheckboxListTile(
                                value: isSelected,
                                activeColor: AdminTheme.primary,
                                onChanged: (val) {
                                  setState(() {
                                    if (val == true) {
                                      _selectedStudentIds.add(student.id);
                                    } else {
                                      _selectedStudentIds.remove(student.id);
                                    }
                                  });
                                },
                                title: Text(student.fullName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 13)),
                                subtitle: Text(
                                  'رقم القيد: ${student.studentNumber} • القسم: ${student.departmentName}',
                                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted),
                                ),
                              );
                            },
                          ),
                        ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),

            // Footer / Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تم اختيار ${_selectedStudentIds.length} طالب',
                  style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: AdminTheme.primary),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                    const SizedBox(width: AdminTheme.spacingSM),
                    ElevatedButton.icon(
                      key: const Key('confirm_enroll_batch_btn'),
                      onPressed: _isEnrolling ? null : _handleEnroll,
                      icon: _isEnrolling
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.check_circle_rounded, size: 18),
                      label: Text(
                        'تسجيل (${_selectedStudentIds.length}) في الشعبة',
                        style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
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
          ],
        ),
      ),
    );
  }
}
