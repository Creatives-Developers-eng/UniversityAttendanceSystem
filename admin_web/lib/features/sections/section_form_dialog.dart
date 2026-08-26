import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import 'models/section_model.dart';

/// SectionFormDialog: Modal to Add or Edit Academic Course Section
class SectionFormDialog extends StatefulWidget {
  final SectionModel? section;
  final CoursesService? coursesService;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const SectionFormDialog({
    super.key,
    this.section,
    this.coursesService,
    required this.onSave,
  });

  @override
  State<SectionFormDialog> createState() => _SectionFormDialogState();
}

class _SectionFormDialogState extends State<SectionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _capacityController;
  late final TextEditingController _classroomController;
  late final TextEditingController _scheduleDayController;
  late final TextEditingController _scheduleTimeController;
  late final CoursesService _coursesService;
  List<CourseModel> _courses = [];
  String? _selectedCourseId;
  String _sectionType = 'THEORY';
  late bool _isActive;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _coursesService = widget.coursesService ?? CoursesService();
    final s = widget.section;
    _codeController = TextEditingController(text: s?.code ?? 'SEC-01');
    _nameController = TextEditingController(text: s?.name ?? 'الشعبة الأولى');
    _capacityController = TextEditingController(text: '${s?.capacity ?? 50}');
    _classroomController = TextEditingController(text: s?.classroom ?? '');
    _scheduleDayController = TextEditingController(text: s?.scheduleDay ?? 'الأحد / الثلاثاء');
    _scheduleTimeController = TextEditingController(text: s?.scheduleTime ?? '08:00 - 09:30');
    _selectedCourseId = s?.courseId ?? 'course-cs-101';
    _sectionType = s?.sectionType ?? 'THEORY';
    _isActive = s?.isActive ?? true;

    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final list = await _coursesService.getCourses();
    if (mounted) {
      setState(() {
        _courses = list;
        if (_courses.isNotEmpty && (_selectedCourseId == null || !_courses.any((c) => c.id == _selectedCourseId))) {
          _selectedCourseId = _courses.first.id;
        }
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _capacityController.dispose();
    _classroomController.dispose();
    _scheduleDayController.dispose();
    _scheduleTimeController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final capacity = int.tryParse(_capacityController.text.trim());
    if (capacity == null || capacity <= 0) {
      setState(() {
        _errorMessage = 'يرجى إدخال طاقة استيعابية صحيحة (أكبر من صفر)';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final selectedCourse = _courses.firstWhere(
        (c) => c.id == _selectedCourseId,
        orElse: () => const CourseModel(
          id: 'course-cs-101',
          code: 'CS101',
          name: 'مقدمة في البرمجة المتقدمة',
          departmentId: 'dept-01',
          departmentName: 'علوم الحاسوب',
        ),
      );

      final data = {
        'code': _codeController.text.trim().toUpperCase(),
        'name': _nameController.text.trim(),
        'course_id': _selectedCourseId,
        'course_name': selectedCourse.name,
        'section_type': _sectionType,
        'capacity': capacity,
        'classroom': _classroomController.text.trim().isEmpty ? null : _classroomController.text.trim(),
        'schedule_day': _scheduleDayController.text.trim().isEmpty ? null : _scheduleDayController.text.trim(),
        'schedule_time': _scheduleTimeController.text.trim().isEmpty ? null : _scheduleTimeController.text.trim(),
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
    final isEdit = widget.section != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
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
                    Text(
                      isEdit ? 'تعديل بيانات الشعبة الدراسية' : 'إضافة شعبة دراسية جديدة',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textPrimary,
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

                // Course Selector
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'المقرر الدراسي التابعة له *',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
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
                          child: Text('${c.code} - ${c.name}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCourseId = val),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Section Type and Code Row
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'نوع الشعبة *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _sectionType,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'THEORY', child: Text('نظري (محاضرة)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 'PRACTICAL', child: Text('عملي (معمل)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                            ],
                            onChanged: (val) => setState(() => _sectionType = val ?? 'THEORY'),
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
                            'رمز الشعبة *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('section_code_input'),
                            controller: _codeController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'SEC-01',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'مطلوب';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Section Name and Capacity Row
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'مسمى الشعبة *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('section_name_input'),
                            controller: _nameController,
                            decoration: InputDecoration(
                              hintText: 'الشعبة الأولى',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'يرجى إدخال مسمى الشعبة';
                              return null;
                            },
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
                            'الطاقة الاستيعابية *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('section_capacity_input'),
                            controller: _capacityController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '50',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'مطلوب';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Classroom and Schedule Time
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'القاعة / المعمل',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('section_classroom_input'),
                            controller: _classroomController,
                            decoration: InputDecoration(
                              hintText: 'مدرج A1 / Lab 2',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AdminTheme.spacingMD),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'أيام وتوقيت المحاضرة',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('section_schedule_input'),
                            controller: _scheduleDayController,
                            decoration: InputDecoration(
                              hintText: 'الأحد / الثلاثاء',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Active Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'حالة الشعبة (متاحة للتسجيل والتحضير)',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                      ),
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
                      key: const Key('save_section_btn'),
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
                              isEdit ? 'حفظ التعديلات' : 'إضافة الشعبة',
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
