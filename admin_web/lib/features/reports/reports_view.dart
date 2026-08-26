import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import 'models/report_model.dart';
import 'report_preview_dialog.dart';
import 'services/reports_service.dart';

/// ReportsView: Comprehensive Academic Attendance Analytics, Debarment Sheets, and PDF/Excel Exports
class ReportsView extends StatefulWidget {
  final ReportsService? service;
  final CoursesService? coursesService;

  const ReportsView({
    super.key,
    this.service,
    this.coursesService,
  });

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  late final ReportsService _service;
  late final CoursesService _coursesService;

  List<CourseModel> _courses = [];
  ReportType _selectedType = ReportType.courseSummary;
  String? _selectedCourseId;
  String? _selectedSectionId;
  final TextEditingController _studentNumberController = TextEditingController();
  bool _includeExcused = true;

  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? ReportsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _loadCourses();
  }

  @override
  void dispose() {
    _studentNumberController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    try {
      final list = await _coursesService.getCourses();
      if (mounted) {
        setState(() => _courses = list);
      }
    } catch (_) {
      // Handled
    }
  }

  Future<void> _handleGenerateReport([ReportType? overrideType]) async {
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    final filter = ReportFilterModel(
      reportType: overrideType ?? _selectedType,
      courseId: _selectedCourseId,
      sectionId: _selectedSectionId,
      studentNumber: _studentNumberController.text.trim().isNotEmpty ? _studentNumberController.text.trim() : null,
      includeExcused: _includeExcused,
    );

    try {
      final rows = await _service.generateReport(filter);
      if (mounted) {
        setState(() => _isGenerating = false);
        await showDialog(
          context: context,
          builder: (context) => ReportPreviewDialog(
            filter: filter,
            rows: rows,
            reportsService: _service,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر استخراج بيانات التقرير';
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'استخراج وتصدير التقارير الإحصائية (Reports & Export)',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                ),
              ),
              Text(
                'توليد كشوفات الغياب ونسب الحرمان الأكاديمي، وتقارير الحضور الدورية المعتمدة بصيغ PDF و Excel',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: AdminTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Overview KPI Cards
          Row(
            children: [
              _buildKpiCard('نسبة الحضور الإجمالية', '91.4%', Icons.pie_chart_outline_rounded, AdminTheme.primary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildKpiCard('الجلسات المنفذة', '1,280', Icons.co_present_rounded, AdminTheme.textPrimary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildKpiCard('طلاب تحت إنذار الحرمان', '14', Icons.warning_amber_rounded, AdminTheme.warning),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildKpiCard('حالات الحرمان النهائي', '3', Icons.gavel_rounded, AdminTheme.error),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),

          // Report Generator Form Card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
              side: const BorderSide(color: AdminTheme.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AdminTheme.spacingLG),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.tune_rounded, size: 20, color: AdminTheme.primary),
                      SizedBox(width: AdminTheme.spacingSM),
                      Text(
                        'إعدادات وفلاتر التقرير المطلوب (Report Builder)',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Report Type Selector
                  const Text('نوع التقرير الأكاديمي *:', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                  const SizedBox(height: AdminTheme.spacingSM),
                  Wrap(
                    spacing: AdminTheme.spacingSM,
                    runSpacing: AdminTheme.spacingSM,
                    children: ReportType.values.map((type) {
                      final isSelected = _selectedType == type;
                      return ChoiceChip(
                        key: Key('report_type_chip_${type.code}'),
                        label: Text(type.titleArabic, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                        selected: isSelected,
                        selectedColor: AdminTheme.primary.withValues(alpha: 0.15),
                        labelStyle: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AdminTheme.primary : AdminTheme.textPrimary,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedType = type);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AdminTheme.spacingMD),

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
                        style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.error, fontSize: 12),
                      ),
                    ),

                  // Scope Selectors
                  Row(
                    children: [
                      // Course Dropdown
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('المقرر الدراسي:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: AdminTheme.border),
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                              child: DropdownButton<String?>(
                                key: const Key('report_course_dropdown'),
                                value: _selectedCourseId,
                                isExpanded: true,
                                underline: const SizedBox.shrink(),
                                hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                                  ..._courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
                                ],
                                onChanged: (val) => setState(() => _selectedCourseId = val),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AdminTheme.spacingMD),

                      // Student Number Input (Optional)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('الرقم الأكاديمي للطالب (اختياري للتقارير الفردية):', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            TextField(
                              key: const Key('report_student_number_input'),
                              controller: _studentNumberController,
                              decoration: InputDecoration(
                                hintText: 'مثال: 44101001',
                                isDense: true,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AdminTheme.spacingMD),

                  // Options & Submit
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            key: const Key('report_include_excused_checkbox'),
                            value: _includeExcused,
                            onChanged: (val) => setState(() => _includeExcused = val ?? true),
                          ),
                          const Text(
                            'احتساب الأعذار المعتمدة رسمياً ضمن الحضور الفعلي',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 13),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        key: const Key('generate_report_btn'),
                        onPressed: _isGenerating ? null : () => _handleGenerateReport(),
                        icon: _isGenerating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.preview_rounded, size: 20),
                        label: Text(
                          _isGenerating ? 'جارٍ التوليد...' : 'توليد ومعاينة التقرير',
                          style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingLG),

          // Quick Presets Section
          const Text(
            'تقارير سريعة بنقرة واحدة (Quick Report Presets)',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          Row(
            children: [
              _buildPresetCard(
                title: 'كشف الحرمان الأكاديمي الرسمي',
                subtitle: 'حصر جميع الطلاب المتجاوزين لنسبة الغياب 25%',
                icon: Icons.gavel_rounded,
                color: AdminTheme.error,
                onTap: () => _handleGenerateReport(ReportType.absenceWarningsDebarment),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildPresetCard(
                title: 'ملخص الحضور العام للفصل',
                subtitle: 'إحصائية شاملة لكافة المقررات والشعب الحالية',
                icon: Icons.summarize_rounded,
                color: AdminTheme.primary,
                onTap: () => _handleGenerateReport(ReportType.courseSummary),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildPresetCard(
                title: 'تقرير التزام الكادر التدريسي',
                subtitle: 'متابعة انتظام الأساتذة ومعدل فتح الجلسات',
                icon: Icons.assignment_ind_rounded,
                color: AdminTheme.secondary,
                onTap: () => _handleGenerateReport(ReportType.teacherCommitment),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          side: const BorderSide(color: AdminTheme.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AdminTheme.spacingMD),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.1),
                foregroundColor: color,
                radius: 20,
                child: Icon(icon, size: 22),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textMuted), overflow: TextOverflow.ellipsis),
                    Text(value, style: TextStyle(fontFamily: 'RobotoMono', fontSize: 20, fontWeight: FontWeight.w800, color: color)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresetCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          side: const BorderSide(color: AdminTheme.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AdminTheme.spacingMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.1),
                  foregroundColor: color,
                  radius: 18,
                  child: Icon(icon, size: 20),
                ),
                const SizedBox(height: AdminTheme.spacingMD),
                Text(
                  title,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: AdminTheme.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
