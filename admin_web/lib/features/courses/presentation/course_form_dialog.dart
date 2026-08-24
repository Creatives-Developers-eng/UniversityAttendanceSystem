import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:admin_web/app/theme.dart';

class CourseFormDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onSaved;

  const CourseFormDialog({
    super.key,
    this.initialData,
    required this.onSaved,
  });

  @override
  State<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _codeController;
  late TextEditingController _titleController;
  late TextEditingController _creditsController;
  
  String? _selectedDepartmentId;
  
  // Mock Departments
  final List<Map<String, String>> _departments = [
    {'id': 'dept-1', 'name': 'تقنية المعلومات'},
    {'id': 'dept-2', 'name': 'علوم الحاسوب'},
    {'id': 'dept-3', 'name': 'هندسة البرمجيات'},
  ];

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.initialData?['course_code'] ?? '');
    _titleController = TextEditingController(text: widget.initialData?['title'] ?? '');
    
    final credits = widget.initialData?['credit_hours'];
    _creditsController = TextEditingController(text: credits != null ? credits.toString() : '3');
    
    _selectedDepartmentId = widget.initialData?['department_id'];
    
    // Auto-select first department if none selected and it's a new course
    if (_selectedDepartmentId == null && _departments.isNotEmpty) {
      _selectedDepartmentId = _departments.first['id'];
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _creditsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onSaved({
        'course_code': _codeController.text.trim().toUpperCase(),
        'title': _titleController.text.trim(),
        'department_id': _selectedDepartmentId,
        'credit_hours': int.tryParse(_creditsController.text) ?? 3,
      });
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialData != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(AdminTheme.spacingXL),
        decoration: BoxDecoration(
          color: AdminTheme.surface,
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          boxShadow: AdminTheme.softShadow,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'تعديل بيانات المقرر' : 'إضافة مقرر جديد',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AdminTheme.textSecondary),
                    splashRadius: 24,
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),
              const Divider(color: AdminTheme.border),
              const SizedBox(height: AdminTheme.spacingMD),

              // Course Code
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: 'رمز المقرر (كود المادة)',
                  hintText: 'مثال: CS101',
                  prefixIcon: const Icon(Icons.qr_code_rounded, color: AdminTheme.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                  ),
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال رمز المقرر';
                  }
                  if (value.trim().length < 3) {
                    return 'يجب أن لا يقل الرمز عن 3 أحرف';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Course Title
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'عنوان المقرر',
                  hintText: 'مثال: برمجة الحاسوب 1',
                  prefixIcon: const Icon(Icons.book_rounded, color: AdminTheme.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال عنوان المقرر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Row for Credits and Department
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Credits
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _creditsController,
                      decoration: InputDecoration(
                        labelText: 'الساعات',
                        prefixIcon: const Icon(Icons.timer_rounded, color: AdminTheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'مطلوب';
                        }
                        final val = int.tryParse(value);
                        if (val == null || val < 1 || val > 10) {
                          return 'غير صالح';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  
                  // Department
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedDepartmentId,
                      decoration: InputDecoration(
                        labelText: 'القسم الأكاديمي',
                        prefixIcon: const Icon(Icons.account_balance_rounded, color: AdminTheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                      ),
                      items: _departments.map((dept) {
                        return DropdownMenuItem<String>(
                          value: dept['id'],
                          child: Text(dept['name']!),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDepartmentId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى اختيار القسم';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AdminTheme.spacingXL),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      foregroundColor: AdminTheme.textSecondary,
                    ),
                    child: const Text('إلغاء'),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(isEditing ? 'حفظ التعديلات' : 'إضافة المقرر'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      foregroundColor: AdminTheme.surface,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
