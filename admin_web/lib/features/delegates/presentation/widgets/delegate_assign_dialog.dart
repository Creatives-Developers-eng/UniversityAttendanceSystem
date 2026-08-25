import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';

class DelegateAssignDialog extends StatefulWidget {
  const DelegateAssignDialog({super.key});

  @override
  State<DelegateAssignDialog> createState() => _DelegateAssignDialogState();
}

class _DelegateAssignDialogState extends State<DelegateAssignDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _selectedStudent;
  String? _selectedSection;

  final List<String> _sections = [
    'شعبة أ - مستوى أول',
    'شعبة ب - مستوى أول',
    'شعبة أ - مستوى ثاني',
    'شعبة ب - مستوى ثاني',
  ];

  Future<void> _assignDelegate() async {
    if (_formKey.currentState!.validate() && _selectedStudent != null && _selectedSection != null) {
      setState(() => _isLoading = true);
      
      // Mock API assign
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        Navigator.of(context).pop({
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': _selectedStudent,
          'student_id': '400${DateTime.now().millisecond}',
          'section': _selectedSection,
          'is_active': true,
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  const Text(
                    'تعيين مندوب جديد',
                    style: TextStyle(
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
                decoration: const InputDecoration(
                  labelText: 'ابحث عن طالب (الاسم أو الرقم الجامعي)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedStudent = value.isNotEmpty ? value : null;
                  });
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الرجاء البحث واختيار طالب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              DropdownButtonFormField<String>(
                initialValue: _selectedSection,
                decoration: const InputDecoration(
                  labelText: 'الشعبة / الدفعة',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.groups_rounded),
                ),
                items: _sections.map((sec) {
                  return DropdownMenuItem(
                    value: sec,
                    child: Text(sec),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedSection = value);
                  }
                },
                validator: (value) {
                  if (value == null) {
                    return 'الرجاء اختيار الشعبة';
                  }
                  return null;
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
                    onPressed: _isLoading ? null : _assignDelegate,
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
                        : const Text('تعيين كمندوب'),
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
