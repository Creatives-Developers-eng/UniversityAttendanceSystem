import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class AcademicYearFormDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;

  const AcademicYearFormDialog({super.key, this.initialData});

  @override
  State<AcademicYearFormDialog> createState() => _AcademicYearFormDialogState();
}

class _AcademicYearFormDialogState extends State<AcademicYearFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _yearNameController;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isCurrent = false;

  @override
  void initState() {
    super.initState();
    _yearNameController = TextEditingController(text: widget.initialData?['year_name'] ?? '');
    
    if (widget.initialData != null) {
      // Assuming mock data might store strings or DateTimes
      final sDate = widget.initialData!['start_date'];
      final eDate = widget.initialData!['end_date'];
      
      _startDate = sDate is DateTime ? sDate : (sDate != null ? DateTime.tryParse(sDate.toString()) : null);
      _endDate = eDate is DateTime ? eDate : (eDate != null ? DateTime.tryParse(eDate.toString()) : null);
      
      _isCurrent = widget.initialData?['is_current'] ?? false;
    }
  }

  @override
  void dispose() {
    _yearNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime initialDate = isStart 
        ? (_startDate ?? DateTime.now()) 
        : (_endDate ?? (_startDate ?? DateTime.now()));
        
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AdminTheme.primary,
              onPrimary: AdminTheme.surface,
              onSurface: AdminTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          // Ensure end date is not before start date
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'لم يتم التحديد';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null || _endDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى تحديد تواريخ البداية والنهاية للسنة الدراسية'),
            backgroundColor: AdminTheme.error,
          ),
        );
        return;
      }
      
      if (_endDate!.isBefore(_startDate!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تاريخ النهاية يجب أن يكون بعد تاريخ البداية'),
            backgroundColor: AdminTheme.error,
          ),
        );
        return;
      }

      Navigator.of(context).pop({
        'year_name': _yearNameController.text.trim(),
        'start_date': _startDate,
        'end_date': _endDate,
        'is_current': _isCurrent,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialData != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      child: Container(
        width: 450,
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
                  Expanded(
                    child: Text(
                      isEditing ? 'تعديل بيانات السنة الدراسية' : 'إضافة سنة دراسية جديدة',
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
              TextFormField(
                controller: _yearNameController,
                decoration: InputDecoration(
                  labelText: 'المسمى الأكاديمي (مثال: 2025-2026)',
                  prefixIcon: const Icon(Icons.abc_rounded, color: AdminTheme.primary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusSM)),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'هذا الحقل مطلوب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AdminTheme.spacingMD),
              Row(
                children: [
                  Expanded(
                    child: _DateSelectorCard(
                      label: 'تاريخ البداية',
                      date: _formatDate(_startDate),
                      onTap: () => _selectDate(context, true),
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  Expanded(
                    child: _DateSelectorCard(
                      label: 'تاريخ النهاية',
                      date: _formatDate(_endDate),
                      onTap: () => _selectDate(context, false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: AdminTheme.border),
                  borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'تعيين كسنة دراسية حالية',
                        style: TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary),
                      ),
                    ),
                    Switch(
                      value: _isCurrent,
                      onChanged: (val) {
                        setState(() {
                          _isCurrent = val;
                        });
                      },
                      activeTrackColor: AdminTheme.accentEmerald,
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
                    label: Text(isEditing ? 'حفظ التعديلات' : 'إضافة السنة الدراسية'),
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

class _DateSelectorCard extends StatelessWidget {
  final String label;
  final String date;
  final VoidCallback onTap;

  const _DateSelectorCard({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
      child: Container(
        padding: const EdgeInsets.all(AdminTheme.spacingMD),
        decoration: BoxDecoration(
          border: Border.all(color: AdminTheme.border),
          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 12)),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    date,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
                  ),
                ),
                const Icon(Icons.calendar_month_rounded, size: 18, color: AdminTheme.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
