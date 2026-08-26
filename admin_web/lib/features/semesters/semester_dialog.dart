import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../academic_years/models/academic_year_model.dart';
import '../academic_years/services/academic_years_service.dart';
import 'models/semester_model.dart';

/// SemesterDialog: Modal dialog to Add or Edit Academic Semesters
class SemesterDialog extends StatefulWidget {
  final SemesterModel? semester;
  final AcademicYearsService? academicYearsService;
  final Future<void> Function(Map<String, dynamic> data) onSave;

  const SemesterDialog({
    super.key,
    this.semester,
    this.academicYearsService,
    required this.onSave,
  });

  @override
  State<SemesterDialog> createState() => _SemesterDialogState();
}

class _SemesterDialogState extends State<SemesterDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final AcademicYearsService _yearsService;
  List<AcademicYearModel> _years = [];
  String? _selectedYearId;
  int _termNumber = 1;
  late DateTime _startDate;
  late DateTime _endDate;
  late bool _isCurrent;
  late bool _isActive;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _yearsService = widget.academicYearsService ?? AcademicYearsService();
    final s = widget.semester;
    _nameController = TextEditingController(text: s?.name ?? 'الفصل الدراسي الأول');
    _codeController = TextEditingController(text: s?.code ?? '');
    _selectedYearId = s?.academicYearId ?? 'year-2025-2026';
    _termNumber = s?.termNumber ?? 1;
    _startDate = s?.startDate ?? DateTime(2025, 9, 1);
    _endDate = s?.endDate ?? DateTime(2026, 1, 20);
    _isCurrent = s?.isCurrent ?? false;
    _isActive = s?.isActive ?? true;

    _loadYears();
  }

  Future<void> _loadYears() async {
    final list = await _yearsService.getAcademicYears();
    if (mounted) {
      setState(() {
        _years = list;
        if (_years.isNotEmpty && (_selectedYearId == null || !_years.any((y) => y.id == _selectedYearId))) {
          _selectedYearId = _years.first.id;
        }
      });
    }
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
        _errorMessage = 'تاريخ نهاية الفصل الدراسي يجب أن يكون بعد تاريخ البداية';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final selectedYear = _years.firstWhere(
        (y) => y.id == _selectedYearId,
        orElse: () => AcademicYearModel(
          id: _selectedYearId ?? 'year-2025-2026',
          name: 'العام الجامعي 2025-2026',
          code: 'AY-25-26',
          startDate: DateTime(2025, 9, 1),
          endDate: DateTime(2026, 6, 30),
        ),
      );

      final data = {
        'academic_year_id': _selectedYearId,
        'academic_year_name': selectedYear.name,
        'name': _nameController.text.trim(),
        'code': _codeController.text.trim().toUpperCase(),
        'term_number': _termNumber,
        'start_date': _startDate.toIso8601String().split('T').first,
        'end_date': _endDate.toIso8601String().split('T').first,
        'is_current': _isCurrent,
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
    final isEdit = widget.semester != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 540),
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
                    isEdit ? 'تعديل الفصل الدراسي' : 'إضافة فصل دراسي جديد',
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

              // Academic Year Selector
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'العام الجامعي التابع له *',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedYearId,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      ),
                    ),
                    items: _years.map((y) {
                      return DropdownMenuItem(
                        value: y.id,
                        child: Text(y.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedYearId = val),
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Row 1: Name and Term Selector
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مسمى الفصل الدراسي *',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          key: const Key('semester_name_input'),
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'الفصل الدراسي الأول',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'يرجى إدخال مسمى الفصل';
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
                          key: const Key('semester_code_input'),
                          controller: _codeController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: 'SEM-25-1',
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
                          key: const Key('pick_sem_start_date_btn'),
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
                          key: const Key('pick_sem_end_date_btn'),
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

              // Set as Current Semester Switch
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
                            'تعيين كفصل دراسي حالي ونشط',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AdminTheme.primaryDark,
                            ),
                          ),
                          Text(
                            'سيتم ربط الجداول والجلسات تلقائياً بهذا الفصل',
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
                      key: const Key('is_current_semester_switch'),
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
                    key: const Key('save_semester_btn'),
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
                            isEdit ? 'حفظ التعديلات' : 'إضافة الفصل الدراسي',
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
