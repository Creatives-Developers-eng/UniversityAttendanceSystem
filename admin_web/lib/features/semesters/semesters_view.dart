import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../academic_years/models/academic_year_model.dart';
import '../academic_years/services/academic_years_service.dart';
import 'models/semester_model.dart';
import 'services/semesters_service.dart';
import 'semester_dialog.dart';

/// SemestersView: Academic Semesters Management View
class SemestersView extends StatefulWidget {
  final SemestersService? service;
  final AcademicYearsService? academicYearsService;

  const SemestersView({
    super.key,
    this.service,
    this.academicYearsService,
  });

  @override
  State<SemestersView> createState() => _SemestersViewState();
}

class _SemestersViewState extends State<SemestersView> {
  late final SemestersService _service;
  late final AcademicYearsService _yearsService;
  List<SemesterModel> _semesters = [];
  List<AcademicYearModel> _years = [];
  String? _selectedYearFilter;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SemestersService();
    _yearsService = widget.academicYearsService ?? AcademicYearsService();
    _initData();
  }

  Future<void> _initData() async {
    final years = await _yearsService.getAcademicYears();
    if (mounted) {
      setState(() {
        _years = years;
      });
    }
    await _loadSemesters();
  }

  Future<void> _loadSemesters() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getSemesters(
        academicYearId: _selectedYearFilter,
      );
      if (mounted) {
        setState(() {
          _semesters = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات الفصول الدراسية';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDialog() async {
    showDialog(
      context: context,
      builder: (context) => SemesterDialog(
        academicYearsService: _yearsService,
        onSave: (data) async {
          await _service.createSemester(data);
          await _loadSemesters();
        },
      ),
    );
  }

  Future<void> _openEditDialog(SemesterModel semester) async {
    showDialog(
      context: context,
      builder: (context) => SemesterDialog(
        semester: semester,
        academicYearsService: _yearsService,
        onSave: (data) async {
          await _service.updateSemester(semester.id, data);
          await _loadSemesters();
        },
      ),
    );
  }

  Future<void> _handleSetCurrent(SemesterModel semester) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد تعيين الفصل الحالي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في تعيين "${semester.name} - ${semester.academicYearName}" كفصل دراسي حالي ونشط للنظام؟',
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
      await _service.setCurrentSemester(semester.id);
      await _loadSemesters();
    }
  }

  Future<void> _handleDelete(SemesterModel semester) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في حذف "${semester.name}"؟',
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
      await _service.deleteSemester(semester.id);
      await _loadSemesters();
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
                    'إدارة الفصول الدراسية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'ربط الفصول بالسنوات الأكاديمية وتحديد الفترات الزمنية للتدريس والامتحانات',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                key: const Key('add_semester_btn'),
                onPressed: _openAddDialog,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'إضافة فصل دراسي',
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

          // Year Filter Bar
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
              side: const BorderSide(color: AdminTheme.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AdminTheme.spacingMD),
              child: Row(
                children: [
                  const Icon(Icons.filter_list_rounded, size: 20, color: AdminTheme.primary),
                  const SizedBox(width: AdminTheme.spacingXS),
                  const Text(
                    'تصفية حسب العام الجامعي:',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  DropdownButton<String?>(
                    key: const Key('year_filter_dropdown'),
                    value: _selectedYearFilter,
                    hint: const Text('جميع الأعوام الدراسية', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('جميع الأعوام الدراسية', style: TextStyle(fontFamily: 'Cairo')),
                      ),
                      ..._years.map((y) => DropdownMenuItem(
                            value: y.id,
                            child: Text(y.name, style: const TextStyle(fontFamily: 'Cairo')),
                          )),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedYearFilter = val);
                      _loadSemesters();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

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
                      onPressed: _loadSemesters,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_semesters.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد فصول دراسية مطابقة',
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
                    DataColumn(label: Text('الفصل الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('العام الجامعي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('تاريخ البداية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('تاريخ النهاية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('المقررات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(_semesters.length, (index) {
                    final sem = _semesters[index];
                    final startStr = '${sem.startDate.year}-${sem.startDate.month.toString().padLeft(2, '0')}-${sem.startDate.day.toString().padLeft(2, '0')}';
                    final endStr = '${sem.endDate.year}-${sem.endDate.month.toString().padLeft(2, '0')}-${sem.endDate.day.toString().padLeft(2, '0')}';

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
                              sem.code,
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
                            sem.name,
                            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                          ),
                        ),
                        DataCell(Text(sem.academicYearName, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text(startStr, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text(endStr, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(Text('${sem.totalCourses} مقررات', style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(
                          sem.isCurrent
                              ? Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AdminTheme.successLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle_rounded, size: 14, color: AdminTheme.success),
                                      SizedBox(width: 4),
                                      Text(
                                        'الفصل الحالي النشط',
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AdminTheme.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    side: const BorderSide(color: AdminTheme.border),
                                  ),
                                  onPressed: () => _handleSetCurrent(sem),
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
                                onPressed: () => _openEditDialog(sem),
                              ),
                              if (!sem.isCurrent)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                  tooltip: 'حذف',
                                  onPressed: () => _handleDelete(sem),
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
