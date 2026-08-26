import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../delegates/services/delegates_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import 'assign_delegate_dialog.dart';
import 'models/delegate_assignment_model.dart';
import 'services/delegate_assignments_service.dart';

/// DelegateAssignmentsView: Central Management of Student Delegate Section Assignments & Offline Hosting Authorizations
class DelegateAssignmentsView extends StatefulWidget {
  final DelegateAssignmentsService? service;
  final DelegatesService? delegatesService;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;

  const DelegateAssignmentsView({
    super.key,
    this.service,
    this.delegatesService,
    this.coursesService,
    this.sectionsService,
  });

  @override
  State<DelegateAssignmentsView> createState() => _DelegateAssignmentsViewState();
}

class _DelegateAssignmentsViewState extends State<DelegateAssignmentsView> {
  late final DelegateAssignmentsService _service;
  late final DelegatesService _delegatesService;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<DelegateAssignmentModel> _assignments = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String _searchQuery = '';
  String? _selectedCourseFilter;
  String? _selectedSectionFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DelegateAssignmentsService();
    _delegatesService = widget.delegatesService ?? DelegatesService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();
    _initData();
  }

  Future<void> _initData() async {
    final courses = await _coursesService.getCourses();
    final sections = await _sectionsService.getSections();
    if (mounted) {
      setState(() {
        _courses = courses;
        _sections = sections;
      });
    }
    await _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getAssignments(
        searchQuery: _searchQuery,
        courseId: _selectedCourseFilter,
        sectionId: _selectedSectionFilter,
      );
      if (mounted) {
        setState(() {
          _assignments = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل قائمة تعيينات المناديب';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAssignDialog() async {
    showDialog(
      context: context,
      builder: (context) => AssignDelegateDialog(
        service: _service,
        delegatesService: _delegatesService,
        coursesService: _coursesService,
        sectionsService: _sectionsService,
        onSave: (data) async {
          await _service.assignDelegateToSection(data);
          await _loadAssignments();
        },
      ),
    );
  }

  Future<void> _openEditDialog(DelegateAssignmentModel assignment) async {
    showDialog(
      context: context,
      builder: (context) => AssignDelegateDialog(
        assignment: assignment,
        service: _service,
        delegatesService: _delegatesService,
        coursesService: _coursesService,
        sectionsService: _sectionsService,
        onSave: (data) async {
          await _service.updateAssignment(assignment.id, data);
          await _loadAssignments();
        },
      ),
    );
  }

  Future<void> _handleDelete(DelegateAssignmentModel assignment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد إلغاء التعيين', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل أنت متأكد من رغبتك في إلغاء تعيين المندوب "${assignment.studentName}" لشعبة ${assignment.sectionName}؟',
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
            child: const Text('إلغاء التعيين', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteAssignment(assignment.id);
      await _loadAssignments();
    }
  }

  Future<void> _handleToggleHosting(DelegateAssignmentModel assignment, bool canHost) async {
    await _service.toggleHostingPermission(assignment.id, canHost);
    await _loadAssignments();
  }

  Future<void> _handleToggleActive(DelegateAssignmentModel assignment, bool active) async {
    await _service.toggleActiveStatus(assignment.id, active);
    await _loadAssignments();
  }

  @override
  Widget build(BuildContext context) {
    final totalAssignments = _assignments.length;
    final offlineHosts = _assignments.where((a) => a.canHostOfflineSession && a.isActive).length;
    final hardwareBound = _assignments.where((a) => a.hardwareBound).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Assign Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة تعيين المناديب للشعب (Delegate Assignments)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'تحديد المندوب المعتمد رسمياً لكل شعبة وصلاحيات استضافة وبث جلسات الحضور الذكية',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              ElevatedButton.icon(
                key: const Key('add_delegate_assignment_btn'),
                onPressed: _openAssignDialog,
                icon: const Icon(Icons.person_add_rounded, size: 20),
                label: const Text(
                  'تعيين مندوب لشعبة',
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
          const SizedBox(height: AdminTheme.spacingMD),

          // Stat Cards
          Row(
            children: [
              _buildStatCard('إجمالي الشعب المسندة', '$totalAssignments', Icons.groups_rounded, AdminTheme.primary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('مخولو بث الجلسات دون اتصال', '$offlineHosts', Icons.wifi_tethering_rounded, AdminTheme.secondary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('أجهزة مقترنة بالعتاد', '$hardwareBound', Icons.phonelink_lock_rounded, AdminTheme.success),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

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
                      key: const Key('search_delegate_assignments_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadAssignments();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم المندوب، الرقم الأكاديمي، أو الشعبة...',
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

                  // Course Filter
                  DropdownButton<String?>(
                    key: const Key('delegate_assignment_course_filter'),
                    value: _selectedCourseFilter,
                    hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCourseFilter = val);
                      _loadAssignments();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Section Filter
                  DropdownButton<String?>(
                    key: const Key('delegate_assignment_section_filter'),
                    value: _selectedSectionFilter,
                    hint: const Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._sections.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedSectionFilter = val);
                      _loadAssignments();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Data Table / States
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
                      onPressed: _loadAssignments,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_assignments.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد تعيينات مناديب مطابقة لمعايير البحث',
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
                                    DataColumn(label: Text('المندوب (الطالب)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المقرر الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الشعبة المسندة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('صفة المندوب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('بث الجلسات دون اتصال', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('اقتران العتاد', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_assignments.length, (index) {
                                    final a = _assignments[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(a.studentName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                                              Text(a.studentNumber, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(a.courseName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(a.courseCode, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.primary)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AdminTheme.primaryLight.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              a.sectionName,
                                              style: const TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: AdminTheme.primaryDark,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: a.isPrimaryDelegate
                                                  ? AdminTheme.primary.withValues(alpha: 0.15)
                                                  : AdminTheme.neutralLight,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              a.roleArabic,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: a.isPrimaryDelegate ? AdminTheme.primary : AdminTheme.neutral,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          InkWell(
                                            onTap: () => _handleToggleHosting(a, !a.canHostOfflineSession),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: a.canHostOfflineSession ? AdminTheme.secondary.withValues(alpha: 0.15) : AdminTheme.neutralLight,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    a.canHostOfflineSession ? Icons.wifi_tethering_rounded : Icons.portable_wifi_off_rounded,
                                                    size: 14,
                                                    color: a.canHostOfflineSession ? AdminTheme.secondary : AdminTheme.neutral,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    a.canHostOfflineSession ? 'مخول بالبث' : 'معطل',
                                                    style: TextStyle(
                                                      fontFamily: 'Cairo',
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                      color: a.canHostOfflineSession ? AdminTheme.secondary : AdminTheme.neutral,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                a.hardwareBound ? Icons.lock_outline_rounded : Icons.lock_open_rounded,
                                                size: 14,
                                                color: a.hardwareBound ? AdminTheme.success : AdminTheme.warning,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                a.hardwareBound ? (a.boundDeviceName ?? 'مقترن') : 'غير مقترن',
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 11,
                                                  color: a.hardwareBound ? AdminTheme.success : AdminTheme.warning,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          InkWell(
                                            onTap: () => _handleToggleActive(a, !a.isActive),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: a.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                a.isActive ? 'مفعل' : 'موقف',
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: a.isActive ? AdminTheme.success : AdminTheme.neutral,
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
                                                tooltip: 'تعديل التعيين',
                                                onPressed: () => _openEditDialog(a),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                                                tooltip: 'إلغاء التعيين',
                                                onPressed: () => _handleDelete(a),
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textMuted)),
                  Text(value, style: TextStyle(fontFamily: 'RobotoMono', fontSize: 20, fontWeight: FontWeight.w800, color: color)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
