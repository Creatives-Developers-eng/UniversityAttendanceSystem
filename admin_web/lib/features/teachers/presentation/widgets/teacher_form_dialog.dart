import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'teacher_role_badge.dart';

class TeacherFormDialog extends StatefulWidget {
  final Map<String, dynamic>? teacher;

  const TeacherFormDialog({super.key, this.teacher});

  @override
  State<TeacherFormDialog> createState() => _TeacherFormDialogState();
}

class _TeacherFormDialogState extends State<TeacherFormDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  
  String _selectedDepartment = 'تقنية المعلومات';
  TeacherRole _selectedRole = TeacherRole.theoretical;

  final List<String> _departments = [
    'تقنية المعلومات',
    'علوم الحاسوب',
    'نظم المعلومات',
    'الأمن السيبراني',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.teacher?['name'] ?? '');
    _emailController = TextEditingController(text: widget.teacher?['email'] ?? '');
    _passwordController = TextEditingController();
    
    if (widget.teacher != null) {
      _selectedDepartment = widget.teacher!['department'];
      _selectedRole = widget.teacher!['role'];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      // Mock API call
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        Navigator.of(context).pop({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'department': _selectedDepartment,
          'role': _selectedRole,
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.teacher != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'تعديل بيانات الأستاذ' : 'إضافة أستاذ جديد',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'إغلاق',
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingLG),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الاسم الكامل مطلوب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'البريد الإلكتروني مطلوب';
                  }
                  if (!value.contains('@')) {
                    return 'صيغة البريد الإلكتروني غير صحيحة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              if (!isEditing) ...[
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة المرور',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'كلمة المرور مطلوبة للأساتذة الجدد';
                    }
                    if (value.length < 6) {
                      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AdminTheme.spacingMD),
              ],

              DropdownButtonFormField<String>(
                initialValue: _selectedDepartment,
                decoration: const InputDecoration(
                  labelText: 'القسم الأكاديمي',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business_rounded),
                ),
                items: _departments.map((dept) {
                  return DropdownMenuItem(
                    value: dept,
                    child: Text(dept),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedDepartment = value);
                  }
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              DropdownButtonFormField<TeacherRole>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'التصنيف',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment_ind_rounded),
                ),
                items: const [
                  DropdownMenuItem(
                    value: TeacherRole.theoretical,
                    child: Text('أستاذ نظري'),
                  ),
                  DropdownMenuItem(
                    value: TeacherRole.practical,
                    child: Text('أستاذ عملي / معيد'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedRole = value);
                  }
                },
              ),

              const SizedBox(height: AdminTheme.spacingLG),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('إلغاء'),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isEditing ? 'حفظ التعديلات' : 'إضافة الأستاذ'),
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
