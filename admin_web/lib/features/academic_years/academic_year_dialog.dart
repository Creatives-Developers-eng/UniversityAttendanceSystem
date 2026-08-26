import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/academic_year_model.dart';

/// AcademicYearDialog: Add or Edit Academic Year with Date Selection Modal
class AcademicYearDialog extends StatefulWidget {
  final AcademicYearModel? academicYear;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const AcademicYearDialog({
    super.key,
    this.academicYear,
    required this.onSave,
  });

  @override
  State<AcademicYearDialog> createState() => _AcademicYearDialogState();
}

class _AcademicYearDialogState extends State<AcademicYearDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late DateTime _startDate;
  late DateTime _endDate;
  late bool _isCurrent;
  late bool _isActive;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final y = widget.academicYear;
    _nameController = TextEditingController(text: y?.name ?? '');
    _codeController = TextEditingController(text: y?.code ?? '');
    _startDate = y?.startDate ?? DateTime(2025, 9, 1);
    _endDate = y?.endDate ?? DateTime(2026, 6, 30);
    _isCurrent = y?.isCurrent ?? false;
    _isActive = y?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      setState(() {
        _errorMessage = 'تاريخ نهاية العام الجامعي يجب أن يكون بعد تاريخ البداية';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final data = {
        'name': _nameController.text.trim(),
        'code': _codeController.text.trim().toUpperCase(),
        'start_date': _startDate.toIso8601String().split('T').first,
        'end_date': _endDate.toIso8601String().split('T').first,
        'is_current': _isCurrent,
        'is_active': _isActive,
        'semesters_count': 2,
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
    final isEdit = widget.academicYear != null;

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
                    isEdit ? 'تعديل العام الجامعي' : 'إضافة عام جامعي جديد',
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

              // Row 1: Name and Code
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مسمى العام الجامعي *',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          key: const Key('year_name_input'),
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'مثال: العام الجامعي 2025-2026',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'يرجى إدخال مسمى العام الجامعي';
                            }
                            return null;
                          },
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
                          'الرمز *',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          key: const Key('year_code_input'),
                          controller: _codeController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: 'AY-25-26',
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
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Date Pickers Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تاريخ البداية',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        OutlinedButton.icon(
                          key: const Key('pick_start_date_btn'),
                          onPressed: _pickStartDate,
                          icon: const Icon(Icons.calendar_today_rounded, size: 16),
                          label: Text(
                            '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            ),
                          ),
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
                          'تاريخ النهاية',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        OutlinedButton.icon(
                          key: const Key('pick_end_date_btn'),
                          onPressed: _pickEndDate,
                          icon: const Icon(Icons.event_available_rounded, size: 16),
                          label: Text(
                            '${_endDate.year}-${_endDate.month.toString().padLeft(2, '0')}-${_endDate.day.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            shape: RoundedRectangleBorder(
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

              // Set as Current Year Switch
              Container(
                padding: const EdgeInsets.all(AdminTheme.spacingSM),
                decoration: BoxDecoration(
                  color: AdminTheme.primaryLight.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  border: Border.all(color: AdminTheme.primaryLight.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تعيين كعام جامعي حالي ونشط',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AdminTheme.primaryDark,
                            ),
                          ),
                          Text(
                            'سيتم اعتماد هذا العام كفترة نشطة لجميع الجلسات والتحضير',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              color: AdminTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: const Key('is_current_switch'),
                      value: _isCurrent,
                      activeTrackColor: AdminTheme.primary,
                      onChanged: (val) {
                        setState(() {
                          _isCurrent = val;
                          if (val) _isActive = true;
                        });
                      },
                    ),
                  ],
                ),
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
                    key: const Key('save_year_btn'),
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
                            isEdit ? 'حفظ التعديلات' : 'إضافة العام الجامعي',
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
