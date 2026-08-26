import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/academic_year_model.dart';
import 'services/academic_years_service.dart';
import 'academic_year_dialog.dart';

/// AcademicYearsView: Academic Years Management with Single Active Year Support
class AcademicYearsView extends StatefulWidget {
  final AcademicYearsService? service;

  const AcademicYearsView({
    super.key,
    this.service,
  });

  @override
  State<AcademicYearsView> createState() => _AcademicYearsViewState();
}

class _AcademicYearsViewState extends State<AcademicYearsView> {
  late final AcademicYearsService _service;
  List<AcademicYearModel> _academicYears = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AcademicYearsService();
    _loadAcademicYears();
  }

  Future<void> _loadAcademicYears() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getAcademicYears();
      if (mounted) {
        setState(() {
          _academicYears = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات السنوات الدراسية';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDialog() async {
    showDialog(
      context: context,
      builder: (context) => AcademicYearDialog(
        onSave: (data) async {
          await _service.createAcademicYear(data);
          await _loadAcademicYears();
        },
      ),
    );
  }

  Future<void> _openEditDialog(AcademicYearModel year) async {
    showDialog(
      context: context,
      builder: (context) => AcademicYearDialog(
        academicYear: year,
        onSave: (data) async {
          await _service.updateAcademicYear(year.id, data);
          await _loadAcademicYears();
        },
      ),
    );
  }

  Future<void> _handleSetCurrent(AcademicYearModel year) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد تعيين العام الحالي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل أنت متأكد من تعيين "${year.name}" كعام جامعي حالي ونشط للنظام؟',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('تأكيد التعيين', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.setCurrentAcademicYear(year.id);
      await _loadAcademicYears();
    }
  }

  Future<void> _handleDelete(AcademicYearModel year) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في حذف "${year.name}"؟',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteAcademicYear(year.id);
      await _loadAcademicYears();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Add Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إدارة السنوات الدراسية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'تحديد الفترات الزمنية للتقويم الجامعي وتعيين العام الدراسي الحالي النشط',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                key: const Key('add_academic_year_btn'),
                onPressed: _openAddDialog,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'إضافة عام دراسي',
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),

          // Content Table / 5 States
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: CircularProgressIndicator(color: AdminTheme.primary),
              ),
            )
          else if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
                    const SizedBox(height: AdminTheme.spacingMD),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textSecondary),
                    ),
                    const SizedBox(height: AdminTheme.spacingSM),
                    ElevatedButton(
                      onPressed: _loadAcademicYears,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_academicYears.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد سنوات دراسية مسجلة',
                  style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted),
                ),
              ),
            )
          else
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                side: const BorderSide(color: AdminTheme.border),
              ),
              child: SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                  columns: const [
                    DataColumn(label: Text('الرمز', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('مسمى العام الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('تاريخ البداية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('تاريخ النهاية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الفصول', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('العام الحالي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(_academicYears.length, (index) {
                    final year = _academicYears[index];
                    final startStr = '${year.startDate.year}-${year.startDate.month.toString().padLeft(2, '0')}-${year.startDate.day.toString().padLeft(2, '0')}';
                    final endStr = '${year.endDate.year}-${year.endDate.month.toString().padLeft(2, '0')}-${year.endDate.day.toString().padLeft(2, '0')}';

                    return DataRow(
                      cells: [
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AdminTheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              year.code,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.primary,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            year.name,
                            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                          ),
                        ),
                        DataCell(Text(startStr, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text(endStr, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text('${year.semestersCount}', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(
                          year.isCurrent
                              ? Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AdminTheme.successLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'العام الحالي (نشط)',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AdminTheme.success,
                                    ),
                                  ),
                                )
                              : OutlinedButton(
                                  onPressed: () => _handleSetCurrent(year),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AdminTheme.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'تعيين كحالي',
                                    style: TextStyle(fontFamily: 'Cairo', fontSize: 11),
                                  ),
                                ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: AdminTheme.primary),
                                tooltip: 'تعديل',
                                onPressed: () => _openEditDialog(year),
                              ),
                              if (!year.isCurrent)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                  tooltip: 'حذف',
                                  onPressed: () => _handleDelete(year),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
