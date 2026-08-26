import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import 'models/session_monitor_model.dart';
import 'services/sessions_monitor_service.dart';
import 'session_details_modal.dart';

/// SessionsMonitorView: Central Live Dashboard for Monitoring All Attendance Sessions in Real-time
class SessionsMonitorView extends StatefulWidget {
  final SessionsMonitorService? service;
  final CoursesService? coursesService;

  const SessionsMonitorView({
    super.key,
    this.service,
    this.coursesService,
  });

  @override
  State<SessionsMonitorView> createState() => _SessionsMonitorViewState();
}

class _SessionsMonitorViewState extends State<SessionsMonitorView> {
  late final SessionsMonitorService _service;
  late final CoursesService _coursesService;

  List<SessionMonitorModel> _sessions = [];
  List<CourseModel> _courses = [];

  String _searchQuery = '';
  String? _selectedCourseFilter;
  String? _selectedStatusFilter;
  String? _selectedHostFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SessionsMonitorService();
    _coursesService = widget.coursesService ?? CoursesService();
    _initData();
  }

  Future<void> _initData() async {
    final courses = await _coursesService.getCourses();
    if (mounted) {
      setState(() => _courses = courses);
    }
    await _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getLiveSessions(
        searchQuery: _searchQuery,
        courseId: _selectedCourseFilter,
        status: _selectedStatusFilter,
        hostType: _selectedHostFilter,
      );
      if (mounted) {
        setState(() {
          _sessions = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل جلسات الحضور المباشرة';
          _isLoading = false;
        });
      }
    }
  }

  void _openDetailsModal(SessionMonitorModel session) {
    showDialog(
      context: context,
      builder: (context) => SessionDetailsModal(
        session: session,
        service: _service,
        onSessionUpdated: _loadSessions,
      ),
    );
  }

  Future<void> _handleForceClose(SessionMonitorModel session) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('إغلاق الجلسة قسرياً', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text('هل أنت متأكد من إنهاء جلسة "${session.sessionCode}" الآن؟', style: const TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.error, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إغلاق قسري', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.forceCloseSession(session.sessionId);
      await _loadSessions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeSessionsCount = _sessions.where((s) => s.isActive).length;
    final totalPresent = _sessions.fold<int>(0, (sum, s) => sum + s.presentCount);
    final totalEnrolled = _sessions.fold<int>(0, (sum, s) => sum + s.totalEnrolled);
    final avgAttendance = totalEnrolled > 0 ? (totalPresent / totalEnrolled) * 100 : 0.0;
    final syncedCount = _sessions.where((s) => s.isSynced).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Refresh Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مراقبة الجلسات الحية (Sessions Live Monitor)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'المراقبة اللحظية لجلسات الحضور الجارية والمكتملة وحالة مزامنة الخادم وسجلات العتاد',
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
              OutlinedButton.icon(
                key: const Key('refresh_sessions_btn'),
                onPressed: _loadSessions,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text(
                  'تحديث لحظي',
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Live Metrics Summary Cards
          Row(
            children: [
              _buildMetricCard('جلسات جارية الآن', '$activeSessionsCount', Icons.sensors_rounded, AdminTheme.success),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildMetricCard('إجمالي الحاضرين', '$totalPresent', Icons.person_pin_circle_rounded, AdminTheme.primary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildMetricCard('متوسط نسبة الحضور', '${avgAttendance.toStringAsFixed(1)}%', Icons.insights_rounded, AdminTheme.secondary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildMetricCard('جلسات متزامنة', '$syncedCount', Icons.cloud_done_rounded, AdminTheme.textPrimary),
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
                      key: const Key('search_sessions_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadSessions();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث بكود الجلسة، اسم المادة، القاعة، أو المستضيف...',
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
                    key: const Key('session_course_filter'),
                    value: _selectedCourseFilter,
                    hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCourseFilter = val);
                      _loadSessions();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Status Filter
                  DropdownButton<String?>(
                    key: const Key('session_status_filter'),
                    value: _selectedStatusFilter,
                    hint: const Text('حالة الجلسة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'ACTIVE', child: Text('جارية الآن', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'LOCKED', child: Text('مغلقة للمسح', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'CLOSED', child: Text('منتهية ومكتملة', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedStatusFilter = val);
                      _loadSessions();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Host Filter
                  DropdownButton<String?>(
                    key: const Key('session_host_filter'),
                    value: _selectedHostFilter,
                    hint: const Text('المستضيف', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'DELEGATE', child: Text('مناديب الشعب', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'TEACHER', child: Text('أساتذة المواد', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedHostFilter = val);
                      _loadSessions();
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
                    Text(_errorMessage!, style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textSecondary)),
                    const SizedBox(height: AdminTheme.spacingSM),
                    ElevatedButton(
                      onPressed: _loadSessions,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_sessions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد جلسات حضور مطابقة لمعايير البحث',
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
                                    DataColumn(label: Text('كود الجلسة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المقرر الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الشعبة والقاعة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المستضيف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الحضور المباشر', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('حالة الجلسة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_sessions.length, (index) {
                                    final s = _sessions[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(s.sessionCode, style: const TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700, color: AdminTheme.primary)),
                                              Text('${s.startTime.hour.toString().padLeft(2, '0')}:${s.startTime.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(s.courseName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(s.courseCode, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.textSecondary)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(s.sectionName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(s.hallName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(s.hostName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                                decoration: BoxDecoration(
                                                  color: s.hostType == 'DELEGATE'
                                                      ? AdminTheme.secondary.withValues(alpha: 0.1)
                                                      : AdminTheme.primaryLight.withValues(alpha: 0.1),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  s.hostTypeArabic,
                                                  style: TextStyle(
                                                    fontFamily: 'Cairo',
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: s.hostType == 'DELEGATE' ? AdminTheme.secondary : AdminTheme.primaryDark,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                '${s.presentCount} / ${s.totalEnrolled} (${s.attendanceRate.toStringAsFixed(0)}%)',
                                                style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12, fontWeight: FontWeight.w700),
                                              ),
                                              const SizedBox(height: 3),
                                              SizedBox(
                                                width: 80,
                                                child: LinearProgressIndicator(
                                                  value: s.totalEnrolled > 0 ? (s.presentCount / s.totalEnrolled) : 0,
                                                  backgroundColor: AdminTheme.border,
                                                  valueColor: AlwaysStoppedAnimation<Color>(
                                                    s.attendanceRate >= 80 ? AdminTheme.success : AdminTheme.warning,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: s.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (s.isActive) ...[
                                                  const Icon(Icons.circle, size: 8, color: AdminTheme.success),
                                                  const SizedBox(width: 4),
                                                ],
                                                Text(
                                                  s.statusArabic,
                                                  style: TextStyle(
                                                    fontFamily: 'Cairo',
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: s.isActive ? AdminTheme.success : AdminTheme.neutral,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                key: Key('view_session_btn_${s.sessionId}'),
                                                icon: const Icon(Icons.visibility_outlined, size: 18, color: AdminTheme.primary),
                                                tooltip: 'استعراض تفاصيل الجلسة',
                                                onPressed: () => _openDetailsModal(s),
                                              ),
                                              if (s.isActive)
                                                IconButton(
                                                  key: Key('close_session_btn_${s.sessionId}'),
                                                  icon: const Icon(Icons.stop_circle_outlined, size: 18, color: AdminTheme.error),
                                                  tooltip: 'إغلاق قسري',
                                                  onPressed: () => _handleForceClose(s),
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

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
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
