import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import 'approval_action_dialog.dart';
import 'models/manual_approval_model.dart';
import 'services/manual_approvals_service.dart';

/// ManualApprovalsView: Central Governance and Approval Workflow for Teacher-Submitted Manual Attendance Exceptions
class ManualApprovalsView extends StatefulWidget {
  final ManualApprovalsService? service;
  final CoursesService? coursesService;

  const ManualApprovalsView({
    super.key,
    this.service,
    this.coursesService,
  });

  @override
  State<ManualApprovalsView> createState() => _ManualApprovalsViewState();
}

class _ManualApprovalsViewState extends State<ManualApprovalsView> {
  late final ManualApprovalsService _service;
  late final CoursesService _coursesService;

  List<ManualApprovalModel> _approvals = [];
  List<CourseModel> _courses = [];

  String _searchQuery = '';
  String? _selectedCourseFilter;
  String? _selectedStatusFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? ManualApprovalsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _initData();
  }

  Future<void> _initData() async {
    final courses = await _coursesService.getCourses();
    if (mounted) {
      setState(() => _courses = courses);
    }
    await _loadApprovals();
  }

  Future<void> _loadApprovals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getApprovals(
        searchQuery: _searchQuery,
        courseId: _selectedCourseFilter,
        status: _selectedStatusFilter,
      );
      if (mounted) {
        setState(() {
          _approvals = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل طلبات التحضير اليدوي';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openApprovalDialog(ManualApprovalModel approval, bool isApproving) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ApprovalActionDialog(
        approval: approval,
        isApproving: isApproving,
        onConfirm: (notes) async {
          if (isApproving) {
            await _service.approveRequest(approval.id, notes: notes);
          } else {
            await _service.rejectRequest(approval.id, reason: notes);
          }
        },
      ),
    );

    if (result == true) {
      await _loadApprovals();
    }
  }

  void _handleExportCsv() {
    _service.exportApprovalsCsv(_approvals);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تصدير كشف طلبات التحضير اليدوي (${_approvals.length} سجل)', style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AdminTheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _approvals.length;
    final pending = _approvals.where((a) => a.isPending).length;
    final approved = _approvals.where((a) => a.isApproved).length;
    final rejected = _approvals.where((a) => a.isRejected).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Export Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اعتماد طلبات التحضير اليدوي (Manual Attendance Approvals)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'حوكمة ومراجعة استثناءات التحضير اليدوي والأعذار الرسمية المرفوعة من الأساتذة لمنع التلاعب',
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
                key: const Key('export_approvals_btn'),
                onPressed: _approvals.isEmpty ? null : _handleExportCsv,
                icon: const Icon(Icons.file_download_outlined, size: 20),
                label: const Text(
                  'تصدير الطلبات (CSV)',
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Stat Cards
          Row(
            children: [
              _buildStatCard('إجمالي الطلبات', '$total', Icons.fact_check_rounded, AdminTheme.textPrimary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('قيد المراجعة والانتظار', '$pending', Icons.pending_actions_rounded, AdminTheme.warning),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('طلبات معتمدة', '$approved', Icons.check_circle_outline_rounded, AdminTheme.success),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('طلبات مرفوضة', '$rejected', Icons.highlight_off_rounded, AdminTheme.error),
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
                      key: const Key('search_approvals_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadApprovals();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الطالب، الرقم الأكاديمي، الأستاذ، أو المبرر...',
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
                    key: const Key('approval_course_filter'),
                    value: _selectedCourseFilter,
                    hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                      ..._courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCourseFilter = val);
                      _loadApprovals();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Status Filter
                  DropdownButton<String?>(
                    key: const Key('approval_status_filter'),
                    value: _selectedStatusFilter,
                    hint: const Text('حالة الطلب', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'PENDING', child: Text('قيد المراجعة', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'APPROVED', child: Text('معتمد', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'REJECTED', child: Text('مرفوض', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedStatusFilter = val);
                      _loadApprovals();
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
                      onPressed: _loadApprovals,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_approvals.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد طلبات تحضير يدوي مطابقة لمعايير البحث',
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
                                    DataColumn(label: Text('الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المقرر والشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('مقدم الطلب (الأستاذ)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المبرر / العذر المرفق', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('تاريخ التقديم', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات الإدارية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_approvals.length, (index) {
                                    final a = _approvals[index];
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
                                              Text('${a.courseCode} • ${a.sectionName}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.primary)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(a.submittedByTeacherName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(a.submittedByTeacherTitle, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          SizedBox(
                                            width: 200,
                                            child: Text(
                                              a.reason,
                                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Text(a.submittedAt.toIso8601String().substring(0, 10), style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12)),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(a.status).withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              a.statusArabic,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: _getStatusColor(a.status),
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          a.isPending
                                              ? Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    ElevatedButton.icon(
                                                      key: Key('approve_btn_${a.id}'),
                                                      onPressed: () => _openApprovalDialog(a, true),
                                                      icon: const Icon(Icons.check_rounded, size: 16),
                                                      label: const Text('اعتماد', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: AdminTheme.success,
                                                        foregroundColor: Colors.white,
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                        visualDensity: VisualDensity.compact,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    OutlinedButton.icon(
                                                      key: Key('reject_btn_${a.id}'),
                                                      onPressed: () => _openApprovalDialog(a, false),
                                                      icon: const Icon(Icons.close_rounded, size: 16),
                                                      label: const Text('رفض', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                                                      style: OutlinedButton.styleFrom(
                                                        foregroundColor: AdminTheme.error,
                                                        side: const BorderSide(color: AdminTheme.error),
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                        visualDensity: VisualDensity.compact,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Text(
                                                  a.reviewNotes != null && a.reviewNotes!.isNotEmpty
                                                      ? a.reviewNotes!
                                                      : (a.isApproved ? 'تم الاعتماد' : 'تم الرفض'),
                                                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted),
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

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return AdminTheme.warning;
      case 'APPROVED':
        return AdminTheme.success;
      case 'REJECTED':
        return AdminTheme.error;
      default:
        return AdminTheme.neutral;
    }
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
}
