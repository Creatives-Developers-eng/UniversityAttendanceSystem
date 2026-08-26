import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/services/courses_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import '../students/services/students_service.dart';
import 'delegate_assign_dialog.dart';
import 'models/delegate_model.dart';
import 'services/delegates_service.dart';

/// DelegatesView: Management of Class/Section Student Delegates & Offline Session Permissions
class DelegatesView extends StatefulWidget {
  final DelegatesService? service;
  final StudentsService? studentsService;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;

  const DelegatesView({
    super.key,
    this.service,
    this.studentsService,
    this.coursesService,
    this.sectionsService,
  });

  @override
  State<DelegatesView> createState() => _DelegatesViewState();
}

class _DelegatesViewState extends State<DelegatesView> {
  late final DelegatesService _service;
  late final StudentsService _studentsService;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<DelegateModel> _delegates = [];
  List<SectionModel> _sections = [];

  String _searchQuery = '';
  String? _selectedSectionFilter;
  bool? _selectedStatusFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DelegatesService();
    _studentsService = widget.studentsService ?? StudentsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();
    _initData();
  }

  Future<void> _initData() async {
    final sections = await _sectionsService.getSections();
    if (mounted) {
      setState(() {
        _sections = sections;
      });
    }
    await _loadDelegates();
  }

  Future<void> _loadDelegates() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getDelegates(
        searchQuery: _searchQuery,
        sectionId: _selectedSectionFilter,
        isActive: _selectedStatusFilter,
      );
      if (mounted) {
        setState(() {
          _delegates = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل قائمة مناديب الشعب والدفعات';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAssignDialog() async {
    showDialog(
      context: context,
      builder: (context) => DelegateAssignDialog(
        delegatesService: _service,
        studentsService: _studentsService,
        coursesService: _coursesService,
        sectionsService: _sectionsService,
        onSave: (data) async {
          await _service.assignDelegate(data);
          await _loadDelegates();
        },
      ),
    );
  }

  Future<void> _openEditDialog(DelegateModel delegate) async {
    showDialog(
      context: context,
      builder: (context) => DelegateAssignDialog(
        delegate: delegate,
        delegatesService: _service,
        studentsService: _studentsService,
        coursesService: _coursesService,
        sectionsService: _sectionsService,
        onSave: (data) async {
          await _service.updateDelegate(delegate.id, data);
          await _loadDelegates();
        },
      ),
    );
  }

  Future<void> _handleRevoke(DelegateModel delegate) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('إلغاء تكليف المندوب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل أنت متأكد من رغبتك في إلغاء تكليف الطالب "${delegate.fullName} (${delegate.studentNumber})" كمندوب لـ ${delegate.sectionName}؟',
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
            child: const Text('إلغاء التكليف', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.revokeDelegate(delegate.id);
      await _loadDelegates();
    }
  }

  Future<void> _handleToggleHosting(DelegateModel delegate, bool canHost) async {
    await _service.toggleHostingPermission(delegate.id, canHost);
    await _loadDelegates();
  }

  Future<void> _handleToggleStatus(DelegateModel delegate, bool active) async {
    await _service.toggleDelegateStatus(delegate.id, active);
    await _loadDelegates();
  }

  @override
  Widget build(BuildContext context) {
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
                      'إدارة مناديب الدفعات والشعب',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'تعيين وتكليف الطلاب كمناديب للشعب الأكاديمية وضبط صلاحيات فتح واستضافة الجلسات بالقاعات',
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
                key: const Key('assign_delegate_btn'),
                onPressed: _openAssignDialog,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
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
                      key: const Key('search_delegate_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadDelegates();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الطالب أو الرقم الجامعي أو المقرر...',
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

                  // Section Filter
                  DropdownButton<String?>(
                    key: const Key('section_filter_dropdown'),
                    value: _selectedSectionFilter,
                    hint: const Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._sections.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedSectionFilter = val);
                      _loadDelegates();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Status Filter
                  DropdownButton<bool?>(
                    key: const Key('status_filter_dropdown'),
                    value: _selectedStatusFilter,
                    hint: const Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: true, child: Text('معتمد فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: false, child: Text('معطل فقط', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedStatusFilter = val);
                      _loadDelegates();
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
                      onPressed: _loadDelegates,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_delegates.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا يوجد مناديب مسجلين مطابقين لمعايير التصفية',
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
                    DataColumn(label: Text('الطالب المندوب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('المقرر والشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الجهاز المقترن (Hardware Bound)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('بث واستضافة الجلسات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('حالة التكليف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                  ],
                  rows: List.generate(_delegates.length, (index) {
                    final del = _delegates[index];
                    return DataRow(
                      cells: [
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(del.fullName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                              Text('رقم القيد: ${del.studentNumber} • ${del.departmentName}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                            ],
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(del.courseName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                              Text(del.sectionName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.primary)),
                            ],
                          ),
                        ),
                        DataCell(
                          del.boundDeviceModel != null
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.phonelink_lock_rounded, size: 16, color: AdminTheme.success),
                                    const SizedBox(width: 6),
                                    Text(
                                      del.boundDeviceModel!,
                                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                                    ),
                                  ],
                                )
                              : const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.warning_amber_rounded, size: 16, color: AdminTheme.warning),
                                    SizedBox(width: 6),
                                    Text(
                                      'غير مقترن بجهاز بعد',
                                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.warning),
                                    ),
                                  ],
                                ),
                        ),
                        DataCell(
                          InkWell(
                            onTap: () => _handleToggleHosting(del, !del.canHostSessions),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: del.canHostSessions ? AdminTheme.secondary.withValues(alpha: 0.15) : AdminTheme.neutralLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    del.canHostSessions ? Icons.wifi_tethering_rounded : Icons.portable_wifi_off_rounded,
                                    size: 14,
                                    color: del.canHostSessions ? AdminTheme.secondary : AdminTheme.neutral,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    del.canHostSessions ? 'مفعل (Server)' : 'موقف',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: del.canHostSessions ? AdminTheme.secondary : AdminTheme.neutral,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          InkWell(
                            onTap: () => _handleToggleStatus(del, !del.isActive),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: del.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                del.isActive ? 'معتمد' : 'معطل',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: del.isActive ? AdminTheme.success : AdminTheme.neutral,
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
                                tooltip: 'تعديل الصلاحيات',
                                onPressed: () => _openEditDialog(del),
                              ),
                              IconButton(
                                icon: const Icon(Icons.person_remove_outlined, size: 18, color: AdminTheme.error),
                                tooltip: 'إلغاء التكليف',
                                onPressed: () => _handleRevoke(del),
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
