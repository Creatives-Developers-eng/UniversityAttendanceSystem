import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class DepartmentFormDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;

  const DepartmentFormDialog({super.key, this.initialData});

  @override
  State<DepartmentFormDialog> createState() => _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends State<DepartmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _nameController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.initialData?['code'] ?? '');
    _nameController = TextEditingController(text: widget.initialData?['name'] ?? '');
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      // Mocking API call delay
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.of(context).pop({
          'id': widget.initialData?['id'],
          'code': _codeController.text.trim(),
          'name': _nameController.text.trim(),
          'is_active': widget.initialData?['is_active'] ?? true,
        });
      }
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
        width: 450,
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        decoration: BoxDecoration(
          color: AdminTheme.surface,
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          border: Border.all(color: AdminTheme.border),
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
                children: [
                  Container(
                    padding: const EdgeInsets.all(AdminTheme.spacingSM),
                    decoration: BoxDecoration(
                      color: AdminTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                    ),
                    child: Icon(
                      isEditing ? Icons.edit_rounded : Icons.add_circle_outline_rounded,
                      color: AdminTheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  Expanded(
                    child: Text(
                      isEditing ? 'تعديل القسم الأكاديمي' : 'إضافة قسم جديد',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AdminTheme.textSecondary),
                    splashRadius: 20,
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingLG),

              // Code Field
              const Text(
                'كود القسم (مثال: CS, IT)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AdminTheme.spacingSM),
              TextFormField(
                controller: _codeController,
                enabled: !isEditing, // Usually codes shouldn't be edited once created
                decoration: InputDecoration(
                  hintText: 'أدخل كود القسم (إنجليزي)',
                  hintStyle: const TextStyle(color: AdminTheme.textMuted),
                  filled: true,
                  fillColor: AdminTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    borderSide: const BorderSide(color: AdminTheme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    borderSide: const BorderSide(color: AdminTheme.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    borderSide: const BorderSide(color: AdminTheme.primary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'هذا الحقل مطلوب';
                  }
                  if (value.length < 2) {
                    return 'الكود قصير جداً';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Name Field
              const Text(
                'اسم القسم',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AdminTheme.spacingSM),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'أدخل اسم القسم الأكاديمي',
                  hintStyle: const TextStyle(color: AdminTheme.textMuted),
                  filled: true,
                  fillColor: AdminTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    borderSide: const BorderSide(color: AdminTheme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    borderSide: const BorderSide(color: AdminTheme.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    borderSide: const BorderSide(color: AdminTheme.primary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'هذا الحقل مطلوب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingXL),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      foregroundColor: AdminTheme.textSecondary,
                    ),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            isEditing ? 'حفظ التعديلات' : 'إضافة القسم',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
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
