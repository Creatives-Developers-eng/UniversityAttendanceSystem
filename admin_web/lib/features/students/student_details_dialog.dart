import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../departments/models/department_model.dart';
import '../departments/services/departments_service.dart';
import 'models/student_model.dart';
import 'services/students_service.dart';

/// StudentDetailsDialog: Comprehensive Student Profile, Academic Data & Device Security Management Modal
class StudentDetailsDialog extends StatefulWidget {
  final StudentModel? student;
  final StudentsService? studentsService;
  final DepartmentsService? departmentsService;
  final Future<void> Function(Map<String, dynamic> data)? onSave;
  final VoidCallback? onSecurityActionCompleted;

  const StudentDetailsDialog({
    super.key,
    this.student,
    this.studentsService,
    this.departmentsService,
    this.onSave,
    this.onSecurityActionCompleted,
  });

  @override
  State<StudentDetailsDialog> createState() => _StudentDetailsDialogState();
}

class _StudentDetailsDialogState extends State<StudentDetailsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _studentNumberController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  late final StudentsService _studentsService;
  late final DepartmentsService _departmentsService;
  List<DepartmentModel> _departments = [];

  String? _selectedDepartmentId;
  int _level = 1;
  late bool _isActive;
  bool _hasBoundDevice = false;
  String? _boundDeviceName;
  bool _hasBiometricTemplate = false;

  bool _isSaving = false;
  bool _isResettingDevice = false;
  bool _isResettingBiometrics = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _studentsService = widget.studentsService ?? StudentsService();
    _departmentsService = widget.departmentsService ?? DepartmentsService();

    final s = widget.student;
    _studentNumberController = TextEditingController(text: s?.studentNumber ?? '');
    _fullNameController = TextEditingController(text: s?.fullName ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');
    _phoneController = TextEditingController(text: s?.phone ?? '');

    _selectedDepartmentId = s?.departmentId ?? 'dept-01';
    _level = s?.level ?? 1;
    _isActive = s?.isActive ?? true;
    _hasBoundDevice = s?.hasBoundDevice ?? false;
    _boundDeviceName = s?.boundDeviceName;
    _hasBiometricTemplate = s?.hasBiometricTemplate ?? false;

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
    _studentNumberController.dispose();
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
      _successMessage = null;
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
        'student_number': _studentNumberController.text.trim(),
        'full_name': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'department_id': _selectedDepartmentId,
        'department_name': dept.name,
        'level': _level,
        'is_active': _isActive,
      };

      if (widget.onSave != null) {
        await widget.onSave!(data);
      } else if (widget.student != null) {
        await _studentsService.updateStudent(widget.student!.id, data);
      } else {
        await _studentsService.createStudent(data);
      }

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

  Future<void> _handleResetDevice() async {
    if (widget.student == null) return;
    setState(() => _isResettingDevice = true);

    try {
      await _studentsService.resetStudentDevice(widget.student!.id);
      setState(() {
        _hasBoundDevice = false;
        _boundDeviceName = null;
        _successMessage = 'تم إلغاء ربط الجهاز بنجاح. يمكن للطالب تسجيل الدخول من جهاز جديد الآن.';
      });
      widget.onSecurityActionCompleted?.call();
    } catch (e) {
      setState(() => _errorMessage = 'تعذر إلغاء ربط الجهاز: $e');
    } finally {
      if (mounted) setState(() => _isResettingDevice = false);
    }
  }

  Future<void> _handleResetBiometrics() async {
    if (widget.student == null) return;
    setState(() => _isResettingBiometrics = true);

    try {
      await _studentsService.resetStudentBiometrics(widget.student!.id);
      setState(() {
        _hasBiometricTemplate = false;
        _successMessage = 'تم إعادة ضبط البصمة الحيوية بنجاح.';
      });
      widget.onSecurityActionCompleted?.call();
    } catch (e) {
      setState(() => _errorMessage = 'تعذر إعادة ضبط البصمة: $e');
    } finally {
      if (mounted) setState(() => _isResettingBiometrics = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.student != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 620),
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
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                          foregroundColor: AdminTheme.primary,
                          radius: 20,
                          child: const Icon(Icons.school_rounded, size: 22),
                        ),
                        const SizedBox(width: AdminTheme.spacingMD),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEdit ? 'الملف الأكاديمي للطالب' : 'تسجيل طالب جديد',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            if (isEdit)
                              Text(
                                '${widget.student!.fullName} (${widget.student!.studentNumber})',
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  color: AdminTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: AdminTheme.spacingMD),

                // Success / Error Banner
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
                if (_successMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: AdminTheme.spacingMD),
                    padding: const EdgeInsets.all(AdminTheme.spacingSM),
                    decoration: BoxDecoration(
                      color: AdminTheme.successLight,
                      borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    ),
                    child: Text(
                      _successMessage!,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: AdminTheme.success,
                        fontSize: 12,
                      ),
                    ),
                  ),

                // Student Number and Full Name Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الرقم الأكاديمي *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('student_number_input'),
                            controller: _studentNumberController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '44101001',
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
                            'الاسم الرباعي للطالب *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('student_name_input'),
                            controller: _fullNameController,
                            decoration: InputDecoration(
                              hintText: 'الاسم الكامل بالعربية',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'يرجى إدخال اسم الطالب';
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
                            'البريد الجامعي / الإلكتروني *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('student_email_input'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'student@univ.edu',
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'رقم الهاتف',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('student_phone_input'),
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

                // Department and Level Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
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
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'المستوى الدراسي',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            initialValue: _level,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 1, child: Text('مستوى 1', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 2, child: Text('مستوى 2', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 3, child: Text('مستوى 3', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 4, child: Text('مستوى 4', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                              DropdownMenuItem(value: 5, child: Text('مستوى 5', style: TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                            ],
                            onChanged: (val) => setState(() => _level = val ?? 1),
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
                        'حالة الحساب (نشط / مسموح له بالتحضير)',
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
                const SizedBox(height: AdminTheme.spacingMD),

                // Device & Biometrics Security Section (Only for existing students)
                if (isEdit) ...[
                  const Divider(),
                  const SizedBox(height: AdminTheme.spacingSM),
                  const Text(
                    'أمان الأجهزة والبصمة الحيوية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AdminTheme.spacingSM),

                  // Linked Device Row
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
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                _hasBoundDevice ? Icons.phone_android_rounded : Icons.phonelink_erase_rounded,
                                color: _hasBoundDevice ? AdminTheme.primary : AdminTheme.neutral,
                                size: 24,
                              ),
                              const SizedBox(width: AdminTheme.spacingMD),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _hasBoundDevice ? 'جهاز مرتبط: ${_boundDeviceName ?? "جهاز ذكي"}' : 'لا يوجد جهاز مقترن حالياً',
                                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      _hasBoundDevice ? 'مقيد بتسجيل الحضور من هذا الجهاز فقط' : 'يمكن ربط جهاز عند أول تسجيل دخول',
                                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_hasBoundDevice)
                          OutlinedButton.icon(
                            key: const Key('reset_device_btn'),
                            onPressed: _isResettingDevice ? null : _handleResetDevice,
                            icon: const Icon(Icons.link_off_rounded, size: 16, color: AdminTheme.warning),
                            label: const Text('فك الاقتران', style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.warning, fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AdminTheme.warning),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AdminTheme.spacingSM),

                  // Biometrics Row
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
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                _hasBiometricTemplate ? Icons.fingerprint_rounded : Icons.fingerprint_outlined,
                                color: _hasBiometricTemplate ? AdminTheme.success : AdminTheme.neutral,
                                size: 24,
                              ),
                              const SizedBox(width: AdminTheme.spacingMD),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _hasBiometricTemplate ? 'البصمة الحيوية: مسجلة وموثقة' : 'البصمة الحيوية: غير مسجلة',
                                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      _hasBiometricTemplate ? 'تستخدم للتحقق الحيوي أثناء التحضير' : 'يتطلب تسجيلها في المعمل أو التطبيق',
                                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_hasBiometricTemplate)
                          OutlinedButton.icon(
                            key: const Key('reset_biometrics_btn'),
                            onPressed: _isResettingBiometrics ? null : _handleResetBiometrics,
                            icon: const Icon(Icons.refresh_rounded, size: 16, color: AdminTheme.error),
                            label: const Text('إعادة الضبط', style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.error, fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AdminTheme.error),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AdminTheme.spacingMD),
                ],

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
                      key: const Key('save_student_btn'),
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
                              isEdit ? 'حفظ التعديلات' : 'تسجيل الطالب',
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
