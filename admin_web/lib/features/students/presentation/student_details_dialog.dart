import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';

class StudentDetailsDialog extends StatelessWidget {
  final Map<String, dynamic> studentData;
  final Function(String, String) onUpdateStatus;
  final Function(String) onResetDevices;

  const StudentDetailsDialog({
    super.key,
    required this.studentData,
    required this.onUpdateStatus,
    required this.onResetDevices,
  });

  String _getStateLabel(String state) {
    switch (state) {
      case 'Active':
        return 'نشط';
      case 'Suspended':
        return 'موقوف';
      case 'Deactivated':
        return 'معطل';
      case 'PendingActivation':
        return 'بانتظار التفعيل';
      default:
        return 'غير معروف';
    }
  }

  Color _getStateColor(String state) {
    switch (state) {
      case 'Active':
        return AdminTheme.success;
      case 'Suspended':
        return Colors.orange;
      case 'Deactivated':
        return AdminTheme.error;
      case 'PendingActivation':
        return Colors.blueGrey;
      default:
        return AdminTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = studentData['account_state'] as String;
    final color = _getStateColor(state);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(AdminTheme.spacingXL),
        decoration: BoxDecoration(
          color: AdminTheme.surface,
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          boxShadow: AdminTheme.softShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                      child: const Icon(Icons.person_rounded, size: 32, color: AdminTheme.primary),
                    ),
                    const SizedBox(width: AdminTheme.spacingMD),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          studentData['full_name'],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        Text(
                          studentData['student_number'],
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: AdminTheme.textSecondary),
                  splashRadius: 24,
                ),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingLG),
            
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shield_rounded, size: 16, color: color),
                  const SizedBox(width: 8),
                  Text(
                    'حالة الحساب: ${_getStateLabel(state)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            const Divider(color: AdminTheme.border),
            const SizedBox(height: AdminTheme.spacingMD),

            // Info Details
            _buildInfoRow(Icons.email_rounded, 'البريد الإلكتروني', studentData['email']),
            const SizedBox(height: AdminTheme.spacingSM),
            _buildInfoRow(Icons.domain_rounded, 'القسم', studentData['department_name']),
            const SizedBox(height: AdminTheme.spacingSM),
            _buildInfoRow(Icons.timeline_rounded, 'المستوى الأكاديمي', studentData['academic_year_name']),
            const SizedBox(height: AdminTheme.spacingLG),
            
            const Text(
              'الإجراءات',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AdminTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            
            // Actions
            Wrap(
              spacing: AdminTheme.spacingMD,
              runSpacing: AdminTheme.spacingMD,
              children: [
                if (state != 'Active')
                  ElevatedButton.icon(
                    onPressed: () {
                      onUpdateStatus(studentData['id'], 'Active');
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.check_circle_rounded),
                    label: const Text('تنشيط الحساب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.success,
                      foregroundColor: Colors.white,
                    ),
                  ),
                if (state == 'Active')
                  ElevatedButton.icon(
                    onPressed: () {
                      onUpdateStatus(studentData['id'], 'Suspended');
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.pause_circle_rounded),
                    label: const Text('إيقاف الحساب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () {
                    onResetDevices(studentData['id']);
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.devices_rounded),
                  label: const Text('إعادة تعيين الأجهزة المرتبطة'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminTheme.error,
                    side: const BorderSide(color: AdminTheme.error),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AdminTheme.textSecondary),
        const SizedBox(width: AdminTheme.spacingSM),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AdminTheme.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AdminTheme.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
