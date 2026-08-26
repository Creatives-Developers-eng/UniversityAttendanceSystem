import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../departments/models/department_model.dart';
import '../departments/services/departments_service.dart';
import 'services/activation_codes_service.dart';

/// GenerateCodesDialog: Modal for generating single or batch device binding codes
class GenerateCodesDialog extends StatefulWidget {
  final ActivationCodesService? service;
  final DepartmentsService? departmentsService;
  final Future<void> Function({
    required bool isBatch,
    required String targetRole,
    required int expiryDays,
    required String departmentName,
    int? count,
    String? userName,
    String? userNumber,
  }) onGenerate;

  const GenerateCodesDialog({
    super.key,
    this.service,
    this.departmentsService,
    required this.onSave,
  }) : onGenerate = onSave;

  // Convenience constructor to match onSave naming
  final Future<void> Function({
    required bool isBatch,
    required String targetRole,
    required int expiryDays,
    required String departmentName,
    int? count,
    String? userName,
    String? userNumber,
  }) onSave;

  @override
  State<GenerateCodesDialog> createState() => _GenerateCodesDialogState();
}

class _GenerateCodesDialogState extends State<GenerateCodesDialog> {
  final _formKey = GlobalKey<FormState>();
  late final DepartmentsService _departmentsService;

  bool _isBatch = true;
  String _targetRole = 'STUDENT';
  int _expiryDays = 7;
  final int _count = 25;

  late final TextEditingController _userNameController;
  late final TextEditingController _userNumberController;
  late final TextEditingController _countController;

  List<DepartmentModel> _departments = [];
  String _selectedDepartmentName = 'علوم الحاسوب';

  bool _isGenerating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _departmentsService = widget.departmentsService ?? DepartmentsService();
    _userNameController = TextEditingController();
    _userNumberController = TextEditingController();
    _countController = TextEditingController(text: '25');
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    final depts = await _departmentsService.getDepartments();
    if (mounted) {
      setState(() {
        _departments = depts;
        if (_departments.isNotEmpty) {
          _selectedDepartmentName = _departments.first.name;
        }
      });
    }
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _userNumberController.dispose();
    _countController.dispose();
    super.dispose();
  }

  Future<void> _handleGenerate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      await widget.onGenerate(
        isBatch: _isBatch,
        targetRole: _targetRole,
        expiryDays: _expiryDays,
        departmentName: _selectedDepartmentName,
        count: _isBatch ? (int.tryParse(_countController.text) ?? _count) : 1,
        userName: _isBatch ? null : _userNameController.text.trim(),
        userNumber: _isBatch ? null : _userNumberController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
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
                            backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                            foregroundColor: AdminTheme.primary,
                            radius: 20,
                            child: const Icon(Icons.qr_code_2_rounded, size: 22),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          const Expanded(
                            child: Text(
                              'توليد رموز التفعيل وربط الأجهزة',
                              style: TextStyle(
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
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: AdminTheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),

                // Mode Selector (Batch vs Single)
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('توليد دفعة (Batch)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                      icon: Icon(Icons.dynamic_feed_rounded, size: 16),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('رمز لمستخدم محدد', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                      icon: Icon(Icons.person_rounded, size: 16),
                    ),
                  ],
                  selected: {_isBatch},
                  onSelectionChanged: (set) => setState(() => _isBatch = set.first),
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Target Role & Department Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الفئة المستهدفة *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            key: const Key('target_role_select'),
                            isExpanded: true,
                            initialValue: _targetRole,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'STUDENT', child: Text('طلاب (Student)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                              DropdownMenuItem(value: 'DELEGATE', child: Text('مناديب (Delegate)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                              DropdownMenuItem(value: 'TEACHER', child: Text('كادر تدريسي (Teacher)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                            ],
                            onChanged: (val) => setState(() => _targetRole = val ?? 'STUDENT'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AdminTheme.spacingMD),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'القسم الأكاديمي *',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          DropdownButtonFormField<String>(
                            key: const Key('department_select'),
                            isExpanded: true,
                            initialValue: _selectedDepartmentName,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                            ),
                            items: _departments.isNotEmpty
                                ? _departments.map((d) => DropdownMenuItem(value: d.name, child: Text(d.name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)))).toList()
                                : const [
                                    DropdownMenuItem(value: 'علوم الحاسوب', child: Text('علوم الحاسوب', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                                    DropdownMenuItem(value: 'هندسة البرمجيات', child: Text('هندسة البرمجيات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                                  ],
                            onChanged: (val) => setState(() => _selectedDepartmentName = val ?? 'علوم الحاسوب'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AdminTheme.spacingMD),

                // Batch Mode Fields
                if (_isBatch) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'عدد الرموز المراد توليدها *',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            TextFormField(
                              key: const Key('batch_count_input'),
                              controller: _countController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'مثال: 50',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'مطلوب';
                                final n = int.tryParse(val);
                                if (n == null || n <= 0 || n > 500) return 'بين 1 و 500';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AdminTheme.spacingMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'صلاحية الرموز *',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            DropdownButtonFormField<int>(
                              key: const Key('expiry_days_select'),
                              isExpanded: true,
                              initialValue: _expiryDays,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(value: 3, child: Text('3 أيام', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                                DropdownMenuItem(value: 7, child: Text('أسبوع واحد (7 أيام)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                                DropdownMenuItem(value: 14, child: Text('أسبوعان (14 يوم)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                                DropdownMenuItem(value: 30, child: Text('شهر كامل (30 يوم)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13))),
                              ],
                              onChanged: (val) => setState(() => _expiryDays = val ?? 7),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Single User Fields
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الرقم الجامعي / الوظيفي *',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            TextFormField(
                              key: const Key('user_number_input'),
                              controller: _userNumberController,
                              decoration: InputDecoration(
                                hintText: '44101001',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                                ),
                              ),
                              validator: (val) {
                                if (!_isBatch && (val == null || val.trim().isEmpty)) return 'مطلوب';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AdminTheme.spacingMD),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'اسم المستخدم الكامل *',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            TextFormField(
                              key: const Key('user_name_input'),
                              controller: _userNameController,
                              decoration: InputDecoration(
                                hintText: 'أحمد محمد العولقي',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                                ),
                              ),
                              validator: (val) {
                                if (!_isBatch && (val == null || val.trim().isEmpty)) return 'مطلوب';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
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
                    ElevatedButton.icon(
                      key: const Key('submit_generate_btn'),
                      onPressed: _isGenerating ? null : _handleGenerate,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.generating_tokens_rounded, size: 18),
                      label: Text(
                        _isBatch ? 'توليد الدفعة' : 'توليد الرمز',
                        style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        ),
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
