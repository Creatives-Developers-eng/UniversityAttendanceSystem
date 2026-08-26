import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import 'models/section_model.dart';
import 'services/sections_service.dart';
import 'section_form_dialog.dart';

/// SectionsListView: Searchable & Filterable Academic Sections CRUD Management View
class SectionsListView extends StatefulWidget {
  final SectionsService? service;
  final CoursesService? coursesService;

  const SectionsListView({
    super.key,
    this.service,
    this.coursesService,
  });

  @override
  State<SectionsListView> createState() => _SectionsListViewState();
}

class _SectionsListViewState extends State<SectionsListView> {
  late final SectionsService _service;
  late final CoursesService _coursesService;
  List<SectionModel> _sections = [];
  List<CourseModel> _courses = [];
  String? _selectedCourseFilter;
  String? _selectedTypeFilter;
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SectionsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _initData();
  }

  Future<void> _initData() async {
    final courses = await _coursesService.getCourses();
    if (mounted) {
      setState(() {
        _courses = courses;
      });
    }
    await _loadSections();
  }

  Future<void> _loadSections() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getSections(
        searchQuery: _searchQuery,
        courseId: _selectedCourseFilter,
        sectionType: _selectedTypeFilter,
      );
      if (mounted) {
        setState(() {
          _sections = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل بيانات الشعب الدراسية';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDialog() async {
    showDialog(
      context: context,
      builder: (context) => SectionFormDialog(
        coursesService: _coursesService,
        onSave: (data) async {
          await _service.createSection(data);
          await _loadSections();
        },
      ),
    );
  }

  Future<void> _openEditDialog(SectionModel section) async {
    showDialog(
      context: context,
      builder: (context) => SectionFormDialog(
        section: section,
        coursesService: _coursesService,
        onSave: (data) async {
          await _service.updateSection(section.id, data);
          await _loadSections();
        },
      ),
    );
  }

  Future<void> _handleDelete(SectionModel section) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في حذف الشعبة "${section.name} (${section.code})"؟',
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
      await _service.deleteSection(section.id);
      await _loadSections();
    }
  }

  Future<void> _handleToggleStatus(SectionModel section, bool active) async {
    await _service.toggleStatus(section.id, active);
    await _loadSections();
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
                    'إدارة الشعب والمجموعات الدراسية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'تقسيم الطلاب إلى شعب نظرية ومجموعات معامل وتحديد القاعات والطاقة الاستيعابية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                key: const Key('add_section_btn'),
                onPressed: _openAddDialog,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text(
                  'إضافة شعبة جديدة',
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

          // Search & Filters Card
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
                  Expanded(
                    flex: 3,
                    child: TextField(
                      key: const Key('search_section_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadSections();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الشعبة أو رمزها أو اسم المقرر...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        filled: true,
                        fillColor: AdminTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                          borderSide: const BorderSide(color: AdminTheme.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  DropdownButton<String?>(
                    key: const Key('course_filter_dropdown'),
                    value: _selectedCourseFilter,
                    hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCourseFilter = val);
                      _loadSections();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  DropdownButton<String?>(
                    key: const Key('type_filter_dropdown'),
                    value: _selectedTypeFilter,
                    hint: const Text('جميع الأنواع', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الأنواع', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'THEORY', child: Text('نظري', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'PRACTICAL', child: Text('عملي', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedTypeFilter = val);
                      _loadSections();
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
                      onPressed: _loadSections,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_sections.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد شعب دراسية مطابقة',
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
                    DataColumn(label: Text('اسم الشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('المقرر الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('النوع', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('القاعة والموعد', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الاستيعاب والمسجلين', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(_sections.length, (index) {
                    final section = _sections[index];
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
                              section.code,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.primary,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(section.name, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                        DataCell(Text(section.courseName, style: const TextStyle(fontFamily: 'Cairo'))),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: section.isTheory ? AdminTheme.primaryLight.withValues(alpha: 0.15) : AdminTheme.secondary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              section.isTheory ? 'نظري' : 'عملي',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: section.isTheory ? AdminTheme.primaryDark : AdminTheme.secondary,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(section.classroom ?? 'غير محدد', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600)),
                              if (section.scheduleDay != null)
                                Text('${section.scheduleDay} (${section.scheduleTime ?? ""})', style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AdminTheme.textMuted)),
                            ],
                          ),
                        ),
                        DataCell(
                          SizedBox(
                            width: 120,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${section.enrolledCount} / ${section.capacity}',
                                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 3),
                                LinearProgressIndicator(
                                  value: section.occupancyRate,
                                  backgroundColor: AdminTheme.border,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    section.occupancyRate >= 0.9 ? AdminTheme.warning : AdminTheme.primary,
                                  ),
                                  minHeight: 5,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ],
                            ),
                          ),
                        ),
                        DataCell(
                          InkWell(
                            onTap: () => _handleToggleStatus(section, !section.isActive),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: section.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                section.isActive ? 'نشط' : 'معطل',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: section.isActive ? AdminTheme.success : AdminTheme.neutral,
                                ),
                              ),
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
                                onPressed: () => _openEditDialog(section),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                tooltip: 'حذف',
                                onPressed: () => _handleDelete(section),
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
