import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/department_model.dart';

/// DepartmentFormDialog: Add or Edit Academic Department Form Modal
class DepartmentFormDialog extends StatefulWidget {
  final DepartmentModel? department;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const DepartmentFormDialog({
    super.key,
    this.department,
    required this.onSave,
  });

  @override
  State<DepartmentFormDialog> createState() => _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends State<DepartmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _nameEnController;
  late final TextEditingController _headController;
  late final TextEditingController _descController;
  late bool _isActive;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final d = widget.department;
    _codeController = TextEditingController(text: d?.code ?? '');
    _nameController = TextEditingController(text: d?.name ?? '');
    _nameEnController = TextEditingController(text: d?.nameEn ?? '');
    _headController = TextEditingController(text: d?.headOfDepartment ?? '');
    _descController = TextEditingController(text: d?.description ?? '');
    _isActive = d?.isActive ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _nameEnController.dispose();
    _headController.dispose();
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
      final data = {
        'code': _codeController.text.trim().toUpperCase(),
        'name': _nameController.text.trim(),
        'name_en': _nameEnController.text.trim().isEmpty ? null : _nameEnController.text.trim(),
        'head_of_department': _headController.text.trim().isEmpty ? null : _headController.text.trim(),
        'description': _descController.text.trim().isEmpty ? null : _descController.text.trim(),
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
    final isEdit = widget.department != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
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
                    isEdit ? 'تعديل بيانات القسم الأكاديمي' : 'إضافة قسم أكاديمي جديد',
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

              // Error banner if any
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

              // Fields Row 1: Code & Arabic Name
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'رمز القسم *',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          key: const Key('dept_code_input'),
                          controller: _codeController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: 'مثال: CS',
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
                          'اسم القسم بالعربية *',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          key: const Key('dept_name_input'),
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'مثال: علوم الحاسوب',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'يرجى إدخال اسم القسم';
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

              // Field 2: English Name
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'اسم القسم بالإنجليزية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    key: const Key('dept_name_en_input'),
                    controller: _nameEnController,
                    decoration: InputDecoration(
                      hintText: 'Computer Science',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Field 3: Head of Department
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'رئيس القسم الأكاديمي',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    key: const Key('dept_head_input'),
                    controller: _headController,
                    decoration: InputDecoration(
                      hintText: 'د. فلان الفلاني',
                      prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      ),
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
                    'حالة القسم (نشط ومتاح للتسجيل)',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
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
                    key: const Key('save_dept_btn'),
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
                            isEdit ? 'حفظ التعديلات' : 'إضافة القسم',
                            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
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
