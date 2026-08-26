import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/audit_log_model.dart';

/// LogDetailsDialog: Modal for inspecting the deep technical and security metadata of an audit trail log
class LogDetailsDialog extends StatelessWidget {
  final AuditLogModel log;

  const LogDetailsDialog({
    super.key,
    required this.log,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 680),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                          backgroundColor: _getSeverityColor(log.severity).withValues(alpha: 0.1),
                          foregroundColor: _getSeverityColor(log.severity),
                          radius: 22,
                          child: Icon(_getSeverityIcon(log.severity), size: 22),
                        ),
                        const SizedBox(width: AdminTheme.spacingMD),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log.actionArabic,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AdminTheme.textPrimary,
                                ),
                              ),
                              Text(
                                log.action,
                                style: const TextStyle(
                                  fontFamily: 'RobotoMono',
                                  fontSize: 12,
                                  color: AdminTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(log.severity).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      log.severityArabic,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _getSeverityColor(log.severity),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Actor Details Card
              Card(
                elevation: 0,
                color: AdminTheme.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  side: const BorderSide(color: AdminTheme.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AdminTheme.spacingMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'بيانات المنفذ والمتصل (Actor & Network):',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AdminTheme.spacingSM),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailRow('المنفذ:', log.performedByUserName),
                          ),
                          Expanded(
                            child: _buildDetailRow('الدور:', log.userRoleArabic),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailRow('البريد الإلكتروني:', log.performedByUserEmail, isMono: true),
                          ),
                          Expanded(
                            child: _buildDetailRow('عنوان IP:', log.ipAddress, isMono: true),
                          ),
                        ],
                      ),
                      if (log.userAgent != null) ...[
                        const SizedBox(height: 6),
                        _buildDetailRow('المتصفح / النظام:', log.userAgent!, isMono: true),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Target & Details
              Card(
                elevation: 0,
                color: AdminTheme.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  side: const BorderSide(color: AdminTheme.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AdminTheme.spacingMD),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الكيان المستهدف والتفاصيل (Target & Details):',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AdminTheme.spacingSM),
                      _buildDetailRow('الكيان المستهدف:', log.targetEntity),
                      const SizedBox(height: 6),
                      _buildDetailRow('التوقيت الزمني:', log.timestamp.toIso8601String().replaceAll('T', ' ').substring(0, 19), isMono: true),
                      const Divider(height: 16),
                      const Text('شرح العملية الإدارية / الحدث:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        log.details,
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AdminTheme.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),

              // Metadata payload (if present)
              if (log.metadata != null && log.metadata!.isNotEmpty) ...[
                const SizedBox(height: AdminTheme.spacingMD),
                Card(
                  elevation: 0,
                  color: AdminTheme.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    side: const BorderSide(color: AdminTheme.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AdminTheme.spacingMD),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'حمولة البيانات الوصفية (Metadata Payload):',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AdminTheme.spacingSM),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AdminTheme.spacingSM),
                          decoration: BoxDecoration(
                            color: AdminTheme.surface,
                            borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                            border: Border.all(color: AdminTheme.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: log.metadata!.entries.map((e) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text(
                                  '${e.key}: ${e.value}',
                                  style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12, color: AdminTheme.textPrimary),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AdminTheme.spacingLG),

              // Close Button
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  key: const Key('close_log_details_btn'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                  ),
                  child: const Text('إغلاق التفاصيل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMono = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textMuted),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: isMono ? 'RobotoMono' : 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
        ),
      ],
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

  IconData _getSeverityIcon(String severity) {
    switch (severity.toUpperCase()) {
      case 'CRITICAL':
        return Icons.security_update_warning_rounded;
      case 'WARNING':
        return Icons.warning_amber_rounded;
      case 'INFO':
      default:
        return Icons.info_outline_rounded;
    }
  }
}
