import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/manual_approval_model.dart';

/// ApprovalActionDialog: Modal for reviewing, approving, or rejecting a teacher-submitted manual attendance request
class ApprovalActionDialog extends StatefulWidget {
  final ManualApprovalModel approval;
  final bool isApproving; // true: Approve flow, false: Reject flow
  final Future<void> Function(String notes) onConfirm;

  const ApprovalActionDialog({
    super.key,
    required this.approval,
    required this.isApproving,
    required this.onConfirm,
  });

  @override
  State<ApprovalActionDialog> createState() => _ApprovalActionDialogState();
}

class _ApprovalActionDialogState extends State<ApprovalActionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _notesController;
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(
      text: widget.isApproving ? 'تم الاعتماد بعد مراجعة العذر والتحقق' : '',
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      await widget.onConfirm(_notesController.text.trim());
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.approval;
    final isApprove = widget.isApproving;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 580),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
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
                            backgroundColor: isApprove
                                ? AdminTheme.success.withValues(alpha: 0.1)
                                : AdminTheme.error.withValues(alpha: 0.1),
                            foregroundColor: isApprove ? AdminTheme.success : AdminTheme.error,
                            radius: 20,
                            child: Icon(
                              isApprove ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: Text(
                              isApprove ? 'اعتماد وقبول التحضير اليدوي' : 'رفض طلب التحضير اليدوي',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textPrimary,
                              ),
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

                // Request Details Card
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'الطالب: ${a.studentName}',
                              style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                            ),
                            Text(
                              a.studentNumber,
                              style: const TextStyle(fontFamily: 'RobotoMono', color: AdminTheme.primary, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'المقرر: ${a.courseName} (${a.courseCode}) • ${a.sectionName}',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                        ),
                        Text(
                          'مقدم الطلب: ${a.submittedByTeacherName} (${a.submittedByTeacherTitle})',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                        ),
                        const Divider(height: 16),
                        const Text(
                          'مبرر الأستاذ / العذر المرفق:',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          a.reason,
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Error Banner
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

                // Review Notes Input
                Text(
                  isApprove ? 'ملاحظات وتوجيهات الاعتماد (اختياري):' : 'سبب الرفض والمبرر الإداري *:',
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                TextFormField(
                  key: const Key('approval_notes_input'),
                  controller: _notesController,
                  maxLines: 3,
                  validator: (val) {
                    if (!isApprove && (val == null || val.trim().isEmpty)) {
                      return 'يرجى توضيح سبب الرفض وإبلاغ الأستاذ';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: isApprove ? 'أدخل أي ملاحظات إدارية للأستاذ...' : 'أدخل سبب الرفض الرسمي...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                  ),
                ),
                const SizedBox(height: AdminTheme.spacingLG),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                    const SizedBox(width: AdminTheme.spacingSM),
                    ElevatedButton(
                      key: const Key('confirm_approval_action_btn'),
                      onPressed: _isProcessing ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isApprove ? AdminTheme.success : AdminTheme.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              isApprove ? 'تأكيد الاعتماد' : 'تأكيد الرفض',
                              style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
