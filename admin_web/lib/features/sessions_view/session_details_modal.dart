import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/session_monitor_model.dart';
import 'services/sessions_monitor_service.dart';

/// SessionDetailsModal: Modal for inspecting real-time session telemetry, logs, anti-fraud metrics, and force close
class SessionDetailsModal extends StatefulWidget {
  final SessionMonitorModel session;
  final SessionsMonitorService? service;
  final VoidCallback? onSessionUpdated;

  const SessionDetailsModal({
    super.key,
    required this.session,
    this.service,
    this.onSessionUpdated,
  });

  @override
  State<SessionDetailsModal> createState() => _SessionDetailsModalState();
}

class _SessionDetailsModalState extends State<SessionDetailsModal> {
  late final SessionsMonitorService _service;
  late SessionMonitorModel _session;

  List<Map<String, dynamic>> _logs = [];
  bool _isLoadingLogs = true;
  bool _isActionInProgress = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SessionsMonitorService();
    _session = widget.session;
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoadingLogs = true);
    final logs = await _service.getSessionAttendanceLogs(_session.sessionId);
    if (mounted) {
      setState(() {
        _logs = logs;
        _isLoadingLogs = false;
      });
    }
  }

  Future<void> _handleForceClose() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد إغلاق الجلسة قسرياً', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل أنت متأكد من رغبتك في إنهاء وإغلاق الجلسة "${_session.sessionCode}" الآن؟ سيتم حفظ كافة سجلات الحضور الحالية ومنع تسجيل أي طالب إضافي.',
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
            child: const Text('إغلاق قسري', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isActionInProgress = true);
      await _service.forceCloseSession(_session.sessionId);
      if (mounted) {
        setState(() {
          _session = _session.copyWith(status: 'CLOSED', endTime: DateTime.now());
          _isActionInProgress = false;
        });
        widget.onSessionUpdated?.call();
      }
    }
  }

  Future<void> _handleSync() async {
    setState(() => _isActionInProgress = true);
    await _service.triggerSessionSync(_session.sessionId);
    if (mounted) {
      setState(() {
        _session = _session.copyWith(isSynced: true);
        _isActionInProgress = false;
      });
      widget.onSessionUpdated?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت مزامنة بيانات الجلسة مع الخادم السحابي بنجاح', style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: AdminTheme.success,
        ),
      );
    }
  }

  void _handleExportCsv() {
    _service.exportSessionCsv(_session, _logs);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تصدير كشف الجلسة بنجاح (${_logs.length} سجل)', style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AdminTheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 760),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _session.isActive
                            ? AdminTheme.success.withValues(alpha: 0.1)
                            : AdminTheme.primary.withValues(alpha: 0.1),
                        foregroundColor: _session.isActive ? AdminTheme.success : AdminTheme.primary,
                        radius: 22,
                        child: Icon(
                          _session.isActive ? Icons.sensors_rounded : Icons.history_rounded,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AdminTheme.spacingMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'تفاصيل الجلسة: ${_session.sessionCode}',
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AdminTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: AdminTheme.spacingSM),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: _session.isActive ? AdminTheme.successLight : AdminTheme.neutralLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _session.statusArabic,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _session.isActive ? AdminTheme.success : AdminTheme.neutral,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${_session.courseName} (${_session.courseCode}) • ${_session.sectionName} • ${_session.hallName}',
                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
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

            // Telemetry KPI Cards
            Row(
              children: [
                _buildKpiCard('إجمالي المسجلين', '${_session.totalEnrolled}', AdminTheme.textPrimary),
                const SizedBox(width: AdminTheme.spacingSM),
                _buildKpiCard('الحاضرين', '${_session.presentCount}', AdminTheme.success),
                const SizedBox(width: AdminTheme.spacingSM),
                _buildKpiCard('الغائبين', '${_session.absentCount}', AdminTheme.error),
                const SizedBox(width: AdminTheme.spacingSM),
                _buildKpiCard('نسبة الحضور', '${_session.attendanceRate.toStringAsFixed(1)}%', AdminTheme.primary),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingMD),

            // Anti-Fraud / Host Information Card
            Card(
              elevation: 0,
              color: AdminTheme.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                side: const BorderSide(color: AdminTheme.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AdminTheme.spacingMD),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AdminTheme.spacingMD,
                  runSpacing: AdminTheme.spacingSM,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person_pin_circle_rounded, size: 18, color: AdminTheme.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'المستضيف: ${_session.hostName} (${_session.hostTypeArabic} - ${_session.hostNumber})',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.security_rounded, size: 18, color: AdminTheme.primary),
                        const SizedBox(width: 6),
                        Text(
                          'دورات تشفير BLE: ${_session.bleNonceRotationsCount}',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                        ),
                        const SizedBox(width: AdminTheme.spacingMD),
                        Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: _session.securityAnomaliesCount > 0 ? AdminTheme.warning : AdminTheme.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'تنبيهات أمنية: ${_session.securityAnomaliesCount}',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _session.securityAnomaliesCount > 0 ? AdminTheme.warning : AdminTheme.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),

            // Live Attendance Logs Table
            const Text(
              'سجل التحقق المباشر للطلاب (Real-time Attendance Logs)',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AdminTheme.spacingSM),

            Expanded(
              child: _isLoadingLogs
                  ? const Center(child: CircularProgressIndicator(color: AdminTheme.primary))
                  : _logs.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد سجلات حضور مسجلة بعد في هذه الجلسة',
                            style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted),
                          ),
                        )
                      : Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            side: const BorderSide(color: AdminTheme.border),
                          ),
                          child: SingleChildScrollView(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                                columns: const [
                                  DataColumn(label: Text('الرقم الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  DataColumn(label: Text('اسم الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  DataColumn(label: Text('وقت التسجيل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  DataColumn(label: Text('طريقة التحقق', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  DataColumn(label: Text('دقة البصمة الحيوية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                ],
                                rows: _logs.map((log) {
                                  final isPresent = log['status'] == 'PRESENT';
                                  final score = log['verification_score'] as double? ?? 0.0;
                                  return DataRow(
                                    cells: [
                                      DataCell(Text(log['student_number']?.toString() ?? '', style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12))),
                                      DataCell(Text(log['student_name']?.toString() ?? '', style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                                      DataCell(Text(log['check_in_time'] != null ? log['check_in_time'].toString().substring(11, 19) : '—', style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12))),
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AdminTheme.primaryLight.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            log['method']?.toString() ?? '',
                                            style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 10, color: AdminTheme.primaryDark),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          isPresent ? '${(score * 100).toStringAsFixed(0)}%' : '—',
                                          style: TextStyle(
                                            fontFamily: 'RobotoMono',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: score >= 0.9 ? AdminTheme.success : AdminTheme.warning,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: isPresent ? AdminTheme.successLight : AdminTheme.errorLight,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            isPresent ? 'حاضر' : 'غائب',
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: isPresent ? AdminTheme.success : AdminTheme.error,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  key: const Key('export_session_csv_btn'),
                  onPressed: _handleExportCsv,
                  icon: const Icon(Icons.file_download_outlined, size: 18),
                  label: const Text('تصدير كشف الجلسة (CSV)', style: TextStyle(fontFamily: 'Cairo')),
                ),
                Row(
                  children: [
                    if (!_session.isSynced)
                      ElevatedButton.icon(
                        key: const Key('sync_session_btn'),
                        onPressed: _isActionInProgress ? null : _handleSync,
                        icon: const Icon(Icons.cloud_sync_rounded, size: 18),
                        label: const Text('مزامنة مع السيرفر', style: TextStyle(fontFamily: 'Cairo')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.secondary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    if (_session.isActive) ...[
                      const SizedBox(width: AdminTheme.spacingSM),
                      ElevatedButton.icon(
                        key: const Key('force_close_session_btn'),
                        onPressed: _isActionInProgress ? null : _handleForceClose,
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        label: const Text('إغلاق قسري للجلسة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.error,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AdminTheme.background,
          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
          border: Border.all(color: AdminTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(fontFamily: 'RobotoMono', fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}
