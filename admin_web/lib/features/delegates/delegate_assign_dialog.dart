import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import '../students/models/student_model.dart';
import '../students/services/students_service.dart';
import 'models/delegate_model.dart';
import 'services/delegates_service.dart';

/// DelegateAssignDialog: Modal for appointing or editing a student section delegate
class DelegateAssignDialog extends StatefulWidget {
  final DelegateModel? delegate;
  final DelegatesService? delegatesService;
  final StudentsService? studentsService;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const DelegateAssignDialog({
    super.key,
    this.delegate,
    this.delegatesService,
    this.studentsService,
    this.coursesService,
    this.sectionsService,
    required this.onSave,
  });

  @override
  State<DelegateAssignDialog> createState() => _DelegateAssignDialogState();
}

class _DelegateAssignDialogState extends State<DelegateAssignDialog> {
  final _formKey = GlobalKey<FormState>();
  late final StudentsService _studentsService;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<StudentModel> _students = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String? _selectedStudentId;
  String? _selectedCourseId;
  String? _selectedSectionId;
  late bool _canHostSessions;
  late bool _isActive;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _studentsService = widget.studentsService ?? StudentsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();

    final d = widget.delegate;
    _selectedStudentId = d?.studentId ?? 'std-1';
    _selectedCourseId = d?.courseId ?? 'crs-01';
    _selectedSectionId = d?.sectionId ?? 'sec-01';
    _canHostSessions = d?.canHostSessions ?? true;
    _isActive = d?.isActive ?? true;

    _loadData();
  }

  Future<void> _loadData() async {
    final students = await _studentsService.getStudents();
    final courses = await _coursesService.getCourses();
    final sections = await _sectionsService.getSections();

    if (mounted) {
      setState(() {
        _students = students;
        _courses = courses;
        _sections = sections;

        if (_students.isNotEmpty && (_selectedStudentId == null || !_students.any((s) => s.id == _selectedStudentId))) {
          _selectedStudentId = _students.first.id;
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
      final student = _students.firstWhere(
        (s) => s.id == _selectedStudentId,
        orElse: () => const StudentModel(
          id: 'std-1',
          studentNumber: '44101001',
          fullName: 'أحمد محمد العولقي',
          email: 'std@university.edu',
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
          nameEn: 'Advanced Software Engineering',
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
          sectionType: 'THEORY',
        ),
      );

      final data = {
        'student_id': _selectedStudentId,
        'student_number': student.studentNumber,
        'full_name': student.fullName,
        'course_id': _selectedCourseId,
        'course_name': course.name,
        'section_id': _selectedSectionId,
        'section_name': section.name,
        'department_name': student.departmentName,
        'bound_device_model': student.boundDeviceName,
        'can_host_sessions': _canHostSessions,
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
    final isEdit = widget.delegate != null;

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
                            backgroundColor: AdminTheme.secondary.withValues(alpha: 0.1),
                            foregroundColor: AdminTheme.secondary,
                            radius: 20,
                            child: const Icon(Icons.assignment_ind_outlined, size: 22),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: Text(
                              isEdit ? 'تعديل صلاحيات وتعيين المندوب' : 'تعيين مندوب جديد للشعبة',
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

                // Student Selector
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اختيار الطالب المرشح كمندوب *',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      key: const Key('delegate_student_select'),
                      isExpanded: true,
                      initialValue: _selectedStudentId,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
                      ),
                      items: _students.map((s) {
                        return DropdownMenuItem(
                          value: s.id,
                          child: Text(
                            '${s.fullName} (${s.studentNumber}) - ${s.departmentName}',
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedStudentId = val),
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
                            key: const Key('delegate_course_select'),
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
                            key: const Key('delegate_section_select'),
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

                // Offline Session Hosting Permission
                Container(
                  padding: const EdgeInsets.all(AdminTheme.spacingMD),
                  decoration: BoxDecoration(
                    color: AdminTheme.background,
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    border: Border.all(color: AdminTheme.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'صلاحية استضافة جلسات الحضور (Offline Server)',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'تمكين المندوب من بث شبكة Wi-Fi محلية واستقبال بصمات زملائه بالقاعة دون اتصال بالإنترنت',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        key: const Key('delegate_hosting_switch'),
                        value: _canHostSessions,
                        activeTrackColor: AdminTheme.secondary,
                        onChanged: (val) => setState(() => _canHostSessions = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Active Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'حالة التعيين (نشط ومفعل)',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Switch(
                      key: const Key('delegate_active_switch'),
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
                      key: const Key('save_delegate_btn'),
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
                              isEdit ? 'حفظ التعديلات' : 'تأكيد التعيين',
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
