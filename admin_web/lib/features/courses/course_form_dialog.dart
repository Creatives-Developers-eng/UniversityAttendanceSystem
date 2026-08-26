import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../departments/models/department_model.dart';
import '../departments/services/departments_service.dart';
import 'models/course_model.dart';

/// CourseFormDialog: Modal to Add or Edit Academic Course
class CourseFormDialog extends StatefulWidget {
  final CourseModel? course;
  final DepartmentsService? departmentsService;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const CourseFormDialog({
    super.key,
    this.course,
    this.departmentsService,
    required this.onSave,
  });

  @override
  State<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _nameEnController;
  late final TextEditingController _descController;
  late final DepartmentsService _departmentsService;
  List<DepartmentModel> _departments = [];
  String? _selectedDeptId;
  int _creditHours = 3;
  int _lectureHours = 2;
  int _labHours = 2;
  int _level = 1;
  late bool _isActive;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _departmentsService = widget.departmentsService ?? DepartmentsService();
    final c = widget.course;
    _codeController = TextEditingController(text: c?.code ?? '');
    _nameController = TextEditingController(text: c?.name ?? '');
    _nameEnController = TextEditingController(text: c?.nameEn ?? '');
    _descController = TextEditingController(text: c?.description ?? '');
    _selectedDeptId = c?.departmentId ?? 'dept-01';
    _creditHours = c?.creditHours ?? 3;
    _lectureHours = c?.lectureHours ?? 2;
    _labHours = c?.labHours ?? 2;
    _level = c?.level ?? 1;
    _isActive = c?.isActive ?? true;

    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    final list = await _departmentsService.getDepartments();
    if (mounted) {
      setState(() {
        _departments = list;
        if (_departments.isNotEmpty && (_selectedDeptId == null || !_departments.any((d) => d.id == _selectedDeptId))) {
          _selectedDeptId = _departments.first.id;
        }
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _nameEnController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final selectedDept = _departments.firstWhere(
        (d) => d.id == _selectedDeptId,
        orElse: () => const DepartmentModel(id: 'dept-01', code: 'CS', name: 'علوم الحاسوب'),
      );

      final data = {
        'code': _codeController.text.trim().toUpperCase(),
        'name': _nameController.text.trim(),
        'name_en': _nameEnController.text.trim().isEmpty ? null : _nameEnController.text.trim(),
        'department_id': _selectedDeptId,
        'department_name': selectedDept.name,
        'credit_hours': _creditHours,
        'lecture_hours': _lectureHours,
        'lab_hours': _labHours,
        'level': _level,
        'is_active': _isActive,
        'description': _descController.text.trim().isEmpty ? null : _descController.text.trim(),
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
    final isEdit = widget.course != null;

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
                      isEdit ? 'تعديل بيانات المقرر الدراسي' : 'إضافة مقرر دراسي جديد',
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

                // Department and Level Row
                Row(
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
                            initialValue: _selectedDeptId,
                            decoration: InputDecoration(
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
                            onChanged: (val) => setState(() => _selectedDeptId = val),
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
                              DropdownMenuItem(value: 1, child: Text('مستوى 1', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                              DropdownMenuItem(value: 2, child: Text('مستوى 2', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                              DropdownMenuItem(value: 3, child: Text('مستوى 3', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                              DropdownMenuItem(value: 4, child: Text('مستوى 4', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                              DropdownMenuItem(value: 5, child: Text('مستوى 5', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                            ],
                            onChanged: (val) => setState(() => _level = val ?? 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Code and Name Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'كود المقرر *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('course_code_input'),
                            controller: _codeController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: 'CS101',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'مطلوب';
                              }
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
                            'اسم المقرر بالعربية *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          TextFormField(
                            key: const Key('course_name_input'),
                            controller: _nameController,
                            decoration: InputDecoration(
                              hintText: 'مقدمة في البرمجة',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'يرجى إدخال اسم المقرر';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // English Name
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اسم المقرر بالإنجليزية',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      key: const Key('course_name_en_input'),
                      controller: _nameEnController,
                      decoration: InputDecoration(
                        hintText: 'Introduction to Programming',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Hours Row (Credit, Lecture, Lab)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الساعات المعتمدة',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            initialValue: _creditHours,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: [1, 2, 3, 4, 5, 6].map((h) {
                              return DropdownMenuItem(value: h, child: Text('$h س', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)));
                            }).toList(),
                            onChanged: (val) => setState(() => _creditHours = val ?? 3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AdminTheme.spacingSM),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ساعات النظري',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            initialValue: _lectureHours,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: [0, 1, 2, 3, 4].map((h) {
                              return DropdownMenuItem(value: h, child: Text('$h س', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)));
                            }).toList(),
                            onChanged: (val) => setState(() => _lectureHours = val ?? 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AdminTheme.spacingSM),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ساعات العملي',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            initialValue: _labHours,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: [0, 1, 2, 3, 4].map((h) {
                              return DropdownMenuItem(value: h, child: Text('$h س', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)));
                            }).toList(),
                            onChanged: (val) => setState(() => _labHours = val ?? 2),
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
                    const Text(
                      'حالة المقرر (نشط ومتاح في الجداول)',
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
                      key: const Key('save_course_btn'),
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
                              isEdit ? 'حفظ التعديلات' : 'إضافة المقرر',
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
