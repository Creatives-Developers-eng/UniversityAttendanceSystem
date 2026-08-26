import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../departments/models/department_model.dart';
import '../departments/services/departments_service.dart';
import 'models/teacher_model.dart';
import 'services/teachers_service.dart';

/// TeacherFormDialog: Modal for adding and editing teaching staff profiles & roles
class TeacherFormDialog extends StatefulWidget {
  final TeacherModel? teacher;
  final TeachersService? teachersService;
  final DepartmentsService? departmentsService;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const TeacherFormDialog({
    super.key,
    this.teacher,
    this.teachersService,
    this.departmentsService,
    required this.onSave,
  });

  @override
  State<TeacherFormDialog> createState() => _TeacherFormDialogState();
}

class _TeacherFormDialogState extends State<TeacherFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _numberController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final DepartmentsService _departmentsService;

  List<DepartmentModel> _departments = [];
  String? _selectedDepartmentId;
  String _academicTitle = 'أستاذ مساعد';
  String _teacherType = 'THEORETICAL';
  late bool _isActive;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _departmentsService = widget.departmentsService ?? DepartmentsService();
    final t = widget.teacher;
    _numberController = TextEditingController(text: t?.teacherNumber ?? 'EMP-1010');
    _fullNameController = TextEditingController(text: t?.fullName ?? '');
    _emailController = TextEditingController(text: t?.email ?? '');
    _phoneController = TextEditingController(text: t?.phone ?? '');
    _selectedDepartmentId = t?.departmentId ?? 'dept-01';
    _academicTitle = t?.academicTitle ?? 'أستاذ مساعد';
    _teacherType = t?.teacherType ?? 'THEORETICAL';
    _isActive = t?.isActive ?? true;

    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    final list = await _departmentsService.getDepartments();
    if (mounted) {
      setState(() {
        _departments = list;
        if (_departments.isNotEmpty &&
            (_selectedDepartmentId == null || !_departments.any((d) => d.id == _selectedDepartmentId))) {
          _selectedDepartmentId = _departments.first.id;
        }
      });
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final dept = _departments.firstWhere(
        (d) => d.id == _selectedDepartmentId,
        orElse: () => const DepartmentModel(
          id: 'dept-01',
          code: 'CS',
          name: 'علوم الحاسوب',
          nameEn: 'Computer Science',
        ),
      );

      final data = {
        'teacher_number': _numberController.text.trim().toUpperCase(),
        'full_name': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'department_id': _selectedDepartmentId,
        'department_name': dept.name,
        'academic_title': _academicTitle,
        'teacher_type': _teacherType,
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
    final isEdit = widget.teacher != null;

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
                            child: const Icon(Icons.person_outline_rounded, size: 22),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: Text(
                              isEdit ? 'تعديل بيانات عضو هيئة التدريس' : 'إضافة عضو هيئة تدريس جديد',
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

                // Number and Full Name Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الرقم الوظيفي / الأكاديمي *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('teacher_number_input'),
                            controller: _numberController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'EMP-1001',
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
                    const SizedBox(width: AdminTheme.spacingMD),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الاسم الكامل واللقب *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('teacher_name_input'),
                            controller: _fullNameController,
                            decoration: InputDecoration(
                              hintText: 'أ.د. عبد الرحمن الحمادي',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'يرجى إدخال اسم الأستاذ';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Email & Phone
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'البريد الإلكتروني الرسمي *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('teacher_email_input'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'teacher@university.edu',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'مطلوب';
                              if (!val.contains('@')) return 'صيغة غير صحيحة';
                              return null;
                            },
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
                            'رقم الهاتف',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('teacher_phone_input'),
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              hintText: '+96777xxxxxxx',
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

                // Department & Academic Title
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'القسم الأكاديمي *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _selectedDepartmentId,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: _departments.map((d) {
                              return DropdownMenuItem(
                                value: d.id,
                                child: Text(d.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedDepartmentId = val),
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
                            'الدرجة العلمية *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _academicTitle,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'أستاذ دكتور', child: Text('أستاذ دكتور (Prof)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 'أستاذ مشارك', child: Text('أستاذ مشارك (Assoc. Prof)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 'أستاذ مساعد', child: Text('أستاذ مساعد (Asst. Prof)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 'محاضر', child: Text('محاضر (Lecturer)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 'معيد / مدرس عملي', child: Text('معيد / مدرس عملي (TA)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                            ],
                            onChanged: (val) => setState(() => _academicTitle = val ?? 'أستاذ مساعد'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Teaching Classification (Role)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'طبيعة التدريس والتكليف *',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _teacherType,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'THEORETICAL', child: Text('كادر نظري فقط (محاضرات نظرية)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                        DropdownMenuItem(value: 'PRACTICAL', child: Text('كادر عملي فقط (معامل وتطبيق)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                        DropdownMenuItem(value: 'BOTH', child: Text('كادر نظري وعملي معاً', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                      ],
                      onChanged: (val) => setState(() => _teacherType = val ?? 'THEORETICAL'),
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
                        'حالة الحساب (نشط / متاح لتعيين المقررات وبدء الجلسات)',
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
                      key: const Key('save_teacher_btn'),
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
                              isEdit ? 'حفظ التعديلات' : 'تسجيل الأستاذ',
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
