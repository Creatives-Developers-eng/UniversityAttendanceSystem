import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../delegates/models/delegate_model.dart';
import '../delegates/services/delegates_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import 'models/delegate_assignment_model.dart';
import 'services/delegate_assignments_service.dart';

/// AssignDelegateDialog: Modal for assigning a student delegate to an academic section with uniqueness validation
class AssignDelegateDialog extends StatefulWidget {
  final DelegateAssignmentModel? assignment;
  final DelegateAssignmentsService? service;
  final DelegatesService? delegatesService;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const AssignDelegateDialog({
    super.key,
    this.assignment,
    this.service,
    this.delegatesService,
    this.coursesService,
    this.sectionsService,
    required this.onSave,
  });

  @override
  State<AssignDelegateDialog> createState() => _AssignDelegateDialogState();
}

class _AssignDelegateDialogState extends State<AssignDelegateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final DelegateAssignmentsService _service;
  late final DelegatesService _delegatesService;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<DelegateModel> _delegates = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String? _selectedDelegateId;
  String? _selectedCourseId;
  String? _selectedSectionId;
  bool _isPrimaryDelegate = true;
  bool _canHostOfflineSession = true;
  bool _isActive = true;

  DelegateAssignmentModel? _existingSectionDelegate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DelegateAssignmentsService();
    _delegatesService = widget.delegatesService ?? DelegatesService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();

    final a = widget.assignment;
    _selectedDelegateId = a?.delegateId;
    _selectedCourseId = a?.courseId;
    _selectedSectionId = a?.sectionId;
    _isPrimaryDelegate = a?.isPrimaryDelegate ?? true;
    _canHostOfflineSession = a?.canHostOfflineSession ?? true;
    _isActive = a?.isActive ?? true;

    _loadData();
  }

  Future<void> _loadData() async {
    final delegates = await _delegatesService.getDelegates();
    final courses = await _coursesService.getCourses();
    final sections = await _sectionsService.getSections();

    if (mounted) {
      setState(() {
        _delegates = delegates;
        _courses = courses;
        _sections = sections;

        if (_delegates.isNotEmpty && (_selectedDelegateId == null || !_delegates.any((d) => d.id == _selectedDelegateId))) {
          _selectedDelegateId = _delegates.first.id;
        }
        if (_courses.isNotEmpty && (_selectedCourseId == null || !_courses.any((c) => c.id == _selectedCourseId))) {
          _selectedCourseId = _courses.first.id;
        }
        if (_sections.isNotEmpty && (_selectedSectionId == null || !_sections.any((s) => s.id == _selectedSectionId))) {
          _selectedSectionId = _sections.first.id;
        }
      });
      _checkSectionConflict();
    }
  }

  Future<void> _checkSectionConflict() async {
    if (_selectedSectionId == null) return;
    final existing = await _service.getPrimaryDelegateForSection(_selectedSectionId!);
    if (mounted) {
      setState(() {
        // If editing the same assignment, do not treat as conflict
        if (existing != null && widget.assignment != null && existing.id == widget.assignment!.id) {
          _existingSectionDelegate = null;
        } else {
          _existingSectionDelegate = existing;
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
      final delegate = _delegates.firstWhere(
        (d) => d.id == _selectedDelegateId,
        orElse: () => const DelegateModel(
          id: 'del-1',
          studentId: 'std-1',
          studentNumber: '44101000',
          fullName: 'صالح عبد الله العولقي',
          courseId: 'crs-01',
          courseName: 'هندسة البرمجيات المتقدمة',
          sectionId: 'sec-01',
          sectionName: 'شعبة 01 (نظري)',
          boundDeviceModel: 'Samsung S22',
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
        'delegate_id': _selectedDelegateId,
        'student_number': delegate.studentNumber,
        'student_name': delegate.fullName,
        'course_id': _selectedCourseId,
        'course_code': course.code,
        'course_name': course.name,
        'section_id': _selectedSectionId,
        'section_name': section.name,
        'department_name': 'علوم الحاسوب',
        'is_primary_delegate': _isPrimaryDelegate,
        'can_host_offline_session': _canHostOfflineSession,
        'hardware_bound': delegate.boundDeviceModel != null,
        'bound_device_name': delegate.boundDeviceModel,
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
                            backgroundColor: AdminTheme.secondary.withValues(alpha: 0.1),
                            foregroundColor: AdminTheme.secondary,
                            radius: 20,
                            child: const Icon(Icons.badge_rounded, size: 22),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: Text(
                              isEdit ? 'تعديل تعيين مندوب الشعبة' : 'تعيين مندوب معتمد للشعبة الدراسية',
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

                // Conflict Warning Banner
                if (_existingSectionDelegate != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: AdminTheme.spacingMD),
                    padding: const EdgeInsets.all(AdminTheme.spacingMD),
                    decoration: BoxDecoration(
                      color: AdminTheme.warningLight,
                      borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      border: Border.all(color: AdminTheme.warning.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AdminTheme.warning, size: 20),
                        const SizedBox(width: AdminTheme.spacingSM),
                        Expanded(
                          child: Text(
                            'تنبيه: يوجد مندوب معتمد مسبقاً لهذه الشعبة: ${_existingSectionDelegate!.studentName} (${_existingSectionDelegate!.studentNumber}). سيؤدي إسناد المندوب الجديد إلى استبداله كمندوب رئيسي.',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: AdminTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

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

                // Delegate Selector
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'المندوب المعتمد (الطالب) *',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      key: const Key('assignment_delegate_select'),
                      isExpanded: true,
                      initialValue: _selectedDelegateId,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
                      ),
                      items: _delegates.map((d) {
                        return DropdownMenuItem(
                          value: d.id,
                          child: Text(
                            '${d.fullName} (${d.studentNumber}) ${d.boundDeviceModel != null ? '• [جهاز مقترن]' : ''}',
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedDelegateId = val),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Course & Section Selectors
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
                            key: const Key('assignment_delegate_course_select'),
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
                            key: const Key('assignment_delegate_section_select'),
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
                            onChanged: (val) {
                              setState(() => _selectedSectionId = val);
                              _checkSectionConflict();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Primary Delegate Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'مندوب رئيسي معتمد للشعبة (Primary Delegate)',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Switch(
                      key: const Key('assignment_primary_delegate_switch'),
                      value: _isPrimaryDelegate,
                      activeTrackColor: AdminTheme.primary,
                      onChanged: (val) => setState(() => _isPrimaryDelegate = val),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Offline Hosting Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'صلاحية بث وتوليد جلسات الحضور دون اتصال (Offline Session Hosting)',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Switch(
                      key: const Key('assignment_offline_hosting_switch'),
                      value: _canHostOfflineSession,
                      activeTrackColor: AdminTheme.secondary,
                      onChanged: (val) => setState(() => _canHostOfflineSession = val),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Active Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'حالة التعيين (نشط ومفعل)',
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
                      key: const Key('save_delegate_assignment_btn'),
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
