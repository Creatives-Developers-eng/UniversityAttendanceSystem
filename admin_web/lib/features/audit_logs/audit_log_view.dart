import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'log_details_dialog.dart';
import 'models/audit_log_model.dart';
import 'services/audit_logs_service.dart';

/// AuditLogView: Comprehensive Security Audit Trail, Administrative Action Logs, and Anomaly Monitoring
class AuditLogView extends StatefulWidget {
  final AuditLogsService? service;

  const AuditLogView({
    super.key,
    this.service,
  });

  @override
  State<AuditLogView> createState() => _AuditLogViewState();
}

class _AuditLogViewState extends State<AuditLogView> {
  late final AuditLogsService _service;

  List<AuditLogModel> _logs = [];
  String _searchQuery = '';
  String? _selectedSeverity;
  String? _selectedRole;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AuditLogsService();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getAuditLogs(
        searchQuery: _searchQuery,
        severity: _selectedSeverity,
        userRole: _selectedRole,
      );
      if (mounted) {
        setState(() {
          _logs = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل سجلات التدقيق والأمان';
          _isLoading = false;
        });
      }
    }
  }

  void _handleExportCsv() {
    _service.exportAuditLogsCsv(_logs);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تصدير سجلات التدقيق والأمان (${_logs.length} سجل)', style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AdminTheme.primary,
      ),
    );
  }

  Future<void> _viewLogDetails(AuditLogModel log) async {
    await showDialog(
      context: context,
      builder: (context) => LogDetailsDialog(log: log),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _logs.length;
    final critical = _logs.where((l) => l.isCritical).length;
    final warnings = _logs.where((l) => l.isWarning).length;
    final info = _logs.where((l) => l.isInfo).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Export
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سجلات التدقيق والعمليات الأمنية (Audit Logs & Security Trail)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'تتبع كافة الأحداث الحساسة، التعديلات الإدارية، تسجيلات الدخول، وإعادة ضبط الأجهزة لمنع التلاعب وضمان المساءلة',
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
                key: const Key('export_audit_logs_btn'),
                onPressed: _logs.isEmpty ? null : _handleExportCsv,
                icon: const Icon(Icons.file_download_outlined, size: 20),
                label: const Text(
                  'تصدير السجلات (CSV)',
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

          // Security KPI Overview Cards
          Row(
            children: [
              _buildKpiCard('إجمالي العمليات المدققة', '$total', Icons.history_rounded, AdminTheme.textPrimary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildKpiCard('أحداث أمنية حرجة', '$critical', Icons.security_rounded, AdminTheme.error),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildKpiCard('تنبيهات واستثناءات', '$warnings', Icons.warning_amber_rounded, AdminTheme.warning),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildKpiCard('إجراءات إدارية اعتيادية', '$info', Icons.admin_panel_settings_outlined, AdminTheme.primary),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Search & Filter Toolbar Card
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
                      key: const Key('search_audit_logs_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadLogs();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم المستخدم، البريد، عنوان IP، الحدث، أو التفاصيل...',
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

                  // Severity Filter
                  DropdownButton<String?>(
                    key: const Key('audit_severity_filter'),
                    value: _selectedSeverity,
                    hint: const Text('مستوى الخطورة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع المستويات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'INFO', child: Text('معلوماتي (INFO)', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'WARNING', child: Text('تحذير (WARNING)', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'CRITICAL', child: Text('حرج (CRITICAL)', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedSeverity = val);
                      _loadLogs();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Role Filter
                  DropdownButton<String?>(
                    key: const Key('audit_role_filter'),
                    value: _selectedRole,
                    hint: const Text('دور المنفذ', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الأدوار', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'ADMIN', child: Text('مسؤول نظام (ADMIN)', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'TEACHER', child: Text('عضو هيئة تدريس', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'DELEGATE', child: Text('مندوب', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'SYSTEM', child: Text('النظام الآلي', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedRole = val);
                      _loadLogs();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Data Table & States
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
                      onPressed: _loadLogs,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_logs.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد سجلات تدقيق مطابقة لمعايير البحث',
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
                                    DataColumn(label: Text('التوقيت الزمني', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المنفذ', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('نوع الحدث والعملية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الكيان المستهدف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('مستوى الخطورة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('عنوان IP', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_logs.length, (index) {
                                    final l = _logs[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Text(
                                            l.timestamp.toIso8601String().replaceAll('T', ' ').substring(0, 19),
                                            style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12),
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(l.performedByUserName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                                              Text(
                                                '${l.userRoleArabic} • ${l.performedByUserEmail}',
                                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted),
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(l.actionArabic, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(l.action, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 10, color: AdminTheme.primary)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          SizedBox(
                                            width: 180,
                                            child: Text(
                                              l.targetEntity,
                                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getSeverityColor(l.severity).withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              l.severityArabic,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: _getSeverityColor(l.severity),
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Text(l.ipAddress, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12)),
                                        ),
                                        DataCell(
                                          OutlinedButton.icon(
                                            key: Key('view_log_btn_${l.id}'),
                                            onPressed: () => _viewLogDetails(l),
                                            icon: const Icon(Icons.visibility_outlined, size: 16),
                                            label: const Text('التفاصيل', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              visualDensity: VisualDensity.compact,
                                            ),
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

  Color _getSeverityColor(String severity) {
    switch (severity.toUpperCase()) {
      case 'CRITICAL':
        return AdminTheme.error;
      case 'WARNING':
        return AdminTheme.warning;
      case 'INFO':
      default:
        return AdminTheme.primary;
    }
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
}
