import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';

class SemesterFormDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onSaved;

  const SemesterFormDialog({
    super.key,
    this.initialData,
    required this.onSaved,
  });

  @override
  State<SemesterFormDialog> createState() => _SemesterFormDialogState();
}

class _SemesterFormDialogState extends State<SemesterFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedYearId;
  String? _selectedType;
  bool _isActive = false;

  final List<Map<String, String>> _mockYears = [
    {'id': 'year-1', 'name': '2024-2025'},
    {'id': 'year-2', 'name': '2025-2026'},
  ];

  final List<Map<String, String>> _semesterTypes = [
    {'value': 'FIRST', 'label': 'الفصل الأول (خريف)'},
    {'value': 'SECOND', 'label': 'الفصل الثاني (ربيع)'},
    {'value': 'SUMMER', 'label': 'الفصل الصيفي'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _selectedYearId = widget.initialData!['academic_year_id'];
      _selectedType = widget.initialData!['semester_type'];
      _isActive = widget.initialData!['is_active'] ?? false;
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onSaved({
        'academic_year_id': _selectedYearId,
        'semester_type': _selectedType,
        'is_active': _isActive,
      });
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialData != null;
    final width = MediaQuery.of(context).size.width;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: width > 600 ? 500 : width * 0.9,
        ),
        child: Container(
          padding: const EdgeInsets.all(AdminTheme.spacingLG),
          decoration: BoxDecoration(
            color: AdminTheme.surface,
            borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
            boxShadow: AdminTheme.softShadow,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        isEditing ? 'تعديل الفصل الدراسي' : 'إضافة فصل دراسي جديد',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AdminTheme.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                      splashRadius: 24,
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingLG),
                
                DropdownButtonFormField<String>(
                  initialValue: _selectedYearId,
                  decoration: const InputDecoration(
                    labelText: 'السنة الدراسية',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today_rounded, color: AdminTheme.primary),
                  ),
                  items: _mockYears.map((year) {
                    return DropdownMenuItem<String>(
                      value: year['id'],
                      child: Text(year['name']!),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedYearId = value;
                    });
                  },
                  validator: (value) => value == null ? 'يرجى اختيار السنة الدراسية' : null,
                ),
                
                const SizedBox(height: AdminTheme.spacingMD),
                
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'نوع الفصل',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.bookmark_border_rounded, color: AdminTheme.primary),
                  ),
                  items: _semesterTypes.map((type) {
                    return DropdownMenuItem<String>(
                      value: type['value'],
                      child: Text(type['label']!),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value;
                    });
                  },
                  validator: (value) => value == null ? 'يرجى اختيار نوع الفصل' : null,
                ),

                const SizedBox(height: AdminTheme.spacingLG),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD, vertical: AdminTheme.spacingSM),
                  decoration: BoxDecoration(
                    color: AdminTheme.background,
                    borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                    border: Border.all(color: AdminTheme.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'تعيين كفصل دراسي حالي',
                          style: TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary),
                        ),
                      ),
                      Switch(
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                        activeTrackColor: AdminTheme.primary.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AdminTheme.spacingXL),
                
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AdminTheme.spacingSM,
                  runSpacing: AdminTheme.spacingSM,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AdminTheme.textSecondary,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      ),
                      child: const Text('إلغاء'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        foregroundColor: AdminTheme.surface,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                      ),
                      icon: Icon(isEditing ? Icons.save_rounded : Icons.add_rounded),
                      label: Text(isEditing ? 'حفظ التعديلات' : 'إضافة الفصل الدراسي'),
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
