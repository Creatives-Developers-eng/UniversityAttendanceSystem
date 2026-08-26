import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import '../teachers/models/teacher_model.dart';
import '../teachers/services/teachers_service.dart';
import 'models/teacher_assignment_model.dart';
import 'services/teacher_assignments_service.dart';

/// AssignTeacherDialog: Modal for assigning a faculty member/assistant to an academic section
class AssignTeacherDialog extends StatefulWidget {
  final TeacherAssignmentModel? assignment;
  final TeacherAssignmentsService? service;
  final TeachersService? teachersService;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const AssignTeacherDialog({
    super.key,
    this.assignment,
    this.service,
    this.teachersService,
    this.coursesService,
    this.sectionsService,
    required this.onSave,
  });

  @override
  State<AssignTeacherDialog> createState() => _AssignTeacherDialogState();
}

class _AssignTeacherDialogState extends State<AssignTeacherDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TeachersService _teachersService;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<TeacherModel> _teachers = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String? _selectedTeacherId;
  String? _selectedCourseId;
  String? _selectedSectionId;
  String _teachingRole = 'PRIMARY';
  bool _isCoordinator = false;
  bool _isActive = true;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _teachersService = widget.teachersService ?? TeachersService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();

    final a = widget.assignment;
    _selectedTeacherId = a?.teacherId;
    _selectedCourseId = a?.courseId;
    _selectedSectionId = a?.sectionId;
    _teachingRole = a?.teachingRole ?? 'PRIMARY';
    _isCoordinator = a?.isCoordinator ?? false;
    _isActive = a?.isActive ?? true;

    _loadData();
  }

  Future<void> _loadData() async {
    final teachers = await _teachersService.getTeachers();
    final courses = await _coursesService.getCourses();
    final sections = await _sectionsService.getSections();

    if (mounted) {
      setState(() {
        _teachers = teachers;
        _courses = courses;
        _sections = sections;

        if (_teachers.isNotEmpty && (_selectedTeacherId == null || !_teachers.any((t) => t.id == _selectedTeacherId))) {
          _selectedTeacherId = _teachers.first.id;
        }
        if (_courses.isNotEmpty && (_selectedCourseId == null || !_courses.any((c) => c.id == _selectedCourseId))) {
          _selectedCourseId = _courses.first.id;
        }
        if (_sections.isNotEmpty && (_selectedSectionId == null || !_sections.any((s) => s.id == _selectedSectionId))) {
          _selectedSectionId = _sections.first.id;
        }
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final teacher = _teachers.firstWhere(
        (t) => t.id == _selectedTeacherId,
        orElse: () => const TeacherModel(
          id: 'tch-1',
          teacherNumber: 'EMP-1001',
          fullName: 'أ.د. عبد الرحمن الحمادي',
          email: 'tch@university.edu',
          departmentId: 'dept-01',
          departmentName: 'علوم الحاسوب',
        ),
      );

      final course = _courses.firstWhere(
        (c) => c.id == _selectedCourseId,
        orElse: () => const CourseModel(
          id: 'crs-01',
          code: 'CS401',
          name: 'هندسة البرمجيات المتقدمة',
          departmentId: 'dept-01',
          departmentName: 'علوم الحاسوب',
        ),
      );

      final section = _sections.firstWhere(
        (s) => s.id == _selectedSectionId,
        orElse: () => const SectionModel(
          id: 'sec-01',
          code: 'SEC-01',
          name: 'شعبة 01 (نظري)',
          courseId: 'crs-01',
          courseName: 'هندسة البرمجيات المتقدمة',
        ),
      );

      final data = {
        'teacher_id': _selectedTeacherId,
        'teacher_number': teacher.teacherNumber,
        'teacher_name': teacher.fullName,
        'academic_title': teacher.academicTitle,
        'course_id': _selectedCourseId,
        'course_code': course.code,
        'course_name': course.name,
        'section_id': _selectedSectionId,
        'section_name': section.name,
        'department_name': teacher.departmentName,
        'teaching_role': _teachingRole,
        'is_coordinator': _isCoordinator,
        'is_active': _isActive,
      };

      await widget.onSave(data);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.assignment != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 580),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                            child: const Icon(Icons.co_present_rounded, size: 22),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: Text(
                              isEdit ? 'تعديل تكليف التدريس' : 'إسناد وتكليف أستاذ لشعبة',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textPrimary,
                              ),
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
                const SizedBox(height: AdminTheme.spacingMD),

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

                // Teacher Selector
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'عضو هيئة التدريس / المساعد *',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      key: const Key('assignment_teacher_select'),
                      isExpanded: true,
                      initialValue: _selectedTeacherId,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
                      ),
                      items: _teachers.map((t) {
                        return DropdownMenuItem(
                          value: t.id,
                          child: Text(
                            '${t.fullName} (${t.teacherNumber}) - ${t.academicTitle}',
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedTeacherId = val),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Course & Section Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'المقرر الأكاديمي *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            key: const Key('assignment_course_select'),
                            isExpanded: true,
                            initialValue: _selectedCourseId,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: _courses.map((c) {
                              return DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedCourseId = val),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AdminTheme.spacingMD),
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الشعبة *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            key: const Key('assignment_section_select'),
                            isExpanded: true,
                            initialValue: _selectedSectionId,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: _sections.map((s) {
                              return DropdownMenuItem(
                                value: s.id,
                                child: Text(s.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedSectionId = val),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Teaching Role
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الدور التدريسي في الشعبة *',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      key: const Key('assignment_role_select'),
                      isExpanded: true,
                      initialValue: _teachingRole,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'PRIMARY', child: Text('أستاذ رئيسي (محاضرات نظرية)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                        DropdownMenuItem(value: 'ASSISTANT', child: Text('معيد / مشرف عملي (تطبيق ومعامل)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                        DropdownMenuItem(value: 'CO_LECTURER', child: Text('محاضر مشارك', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                      ],
                      onChanged: (val) => setState(() => _teachingRole = val ?? 'PRIMARY'),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Coordinator Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'منسق المقرر الأكاديمي (Course Coordinator)',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Switch(
                      key: const Key('assignment_coordinator_switch'),
                      value: _isCoordinator,
                      activeTrackColor: AdminTheme.secondary,
                      onChanged: (val) => setState(() => _isCoordinator = val),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Active Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'حالة التكليف (نشط ومفعل)',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Switch(
                      value: _isActive,
                      activeTrackColor: AdminTheme.primary,
                      onChanged: (val) => setState(() => _isActive = val),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingLG),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                    const SizedBox(width: AdminTheme.spacingSM),
                    ElevatedButton(
                      key: const Key('save_assignment_btn'),
                      onPressed: _isSaving ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              isEdit ? 'حفظ التعديلات' : 'إسناد التكليف',
                              style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
