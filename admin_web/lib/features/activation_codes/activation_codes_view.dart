import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme.dart';
import '../departments/services/departments_service.dart';
import 'generate_codes_dialog.dart';
import 'models/activation_code_model.dart';
import 'services/activation_codes_service.dart';

/// ActivationCodesView: Central Hub for Generating, Monitoring, and Revoking Device Activation Codes
class ActivationCodesView extends StatefulWidget {
  final ActivationCodesService? service;
  final DepartmentsService? departmentsService;

  const ActivationCodesView({
    super.key,
    this.service,
    this.departmentsService,
  });

  @override
  State<ActivationCodesView> createState() => _ActivationCodesViewState();
}

class _ActivationCodesViewState extends State<ActivationCodesView> {
  late final ActivationCodesService _service;
  late final DepartmentsService _departmentsService;

  List<ActivationCodeModel> _codes = [];
  String _searchQuery = '';
  String? _selectedRoleFilter;
  String? _selectedStatusFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? ActivationCodesService();
    _departmentsService = widget.departmentsService ?? DepartmentsService();
    _loadCodes();
  }

  Future<void> _loadCodes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getActivationCodes(
        searchQuery: _searchQuery,
        roleFilter: _selectedRoleFilter,
        statusFilter: _selectedStatusFilter,
      );
      if (mounted) {
        setState(() {
          _codes = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل رموز التفعيل';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openGenerateDialog() async {
    showDialog(
      context: context,
      builder: (context) => GenerateCodesDialog(
        service: _service,
        departmentsService: _departmentsService,
        onSave: ({
          required bool isBatch,
          required String targetRole,
          required int expiryDays,
          required String departmentName,
          int? count,
          String? userName,
          String? userNumber,
        }) async {
          if (isBatch) {
            await _service.generateBatchCodes(
              targetRole: targetRole,
              count: count ?? 25,
              expiryDays: expiryDays,
              departmentName: departmentName,
            );
          } else {
            await _service.generateSingleCode(
              targetRole: targetRole,
              userId: 'usr-${DateTime.now().millisecondsSinceEpoch}',
              userName: userName ?? 'مستخدم',
              userNumber: userNumber ?? 'EMP/STD',
              departmentName: departmentName,
              expiryDays: expiryDays,
            );
          }
          await _loadCodes();
        },
      ),
    );
  }

  Future<void> _handleRevoke(ActivationCodeModel code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('إلغاء رمز التفعيل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل أنت متأكد من رغبتك في إلغاء الرمز "${code.code}" المخصص لـ "${code.targetUserName}"؟ لن يتمكن المستخدم من استخدامه لربط الجهاز.',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('تراجع', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إلغاء الرمز', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.revokeCode(code.id);
      await _loadCodes();
    }
  }

  void _copyToClipboard(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ الرمز "$code" إلى الحافظة بنجاح', style: const TextStyle(fontFamily: 'Cairo')),
        duration: const Duration(seconds: 2),
        backgroundColor: AdminTheme.primaryDark,
      ),
    );
  }

  void _exportCsv() {
    final csv = _service.exportToCsv(_codes);
    Clipboard.setData(ClipboardData(text: csv));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ بيانات الرموز بصيغة CSV إلى الحافظة جاهزة للتصدير والطباعة', style: TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AdminTheme.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = _codes.length;
    final activeCount = _codes.where((c) => c.status == CodeStatus.active && !c.isExpired).length;
    final usedCount = _codes.where((c) => c.status == CodeStatus.used).length;
    final expiredCount = _codes.where((c) => c.isExpired || c.isRevoked).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Top Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة وتوليد رموز التفعيل (Activation Codes)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'توليد رموز ربط الأجهزة بالبصمات ومتابعة استخدامها وإلغاء الرموز المنتهية أو غير المصرح بها',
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    key: const Key('export_codes_btn'),
                    onPressed: _exportCsv,
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('تصدير CSV', style: TextStyle(fontFamily: 'Cairo')),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  ElevatedButton.icon(
                    key: const Key('generate_codes_btn'),
                    onPressed: _openGenerateDialog,
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                    label: const Text(
                      'توليد رموز جديدة',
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
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),

          // Stat Cards
          Row(
            children: [
              _buildStatCard('إجمالي الرموز', totalCount.toString(), Icons.pin_outlined, AdminTheme.primary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('متاحة للتفعيل', activeCount.toString(), Icons.verified_outlined, AdminTheme.success),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('تم تفعيلها واقترانها', usedCount.toString(), Icons.phonelink_lock_rounded, AdminTheme.secondary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard('منتهية أو ملغية', expiredCount.toString(), Icons.history_toggle_off_rounded, AdminTheme.error),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),

          // Search & Filter Toolbar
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
                      key: const Key('search_codes_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadCodes();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث بالرمز أو اسم المستخدم أو الرقم الأكاديمي...',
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

                  // Role Filter
                  DropdownButton<String?>(
                    key: const Key('code_role_filter'),
                    value: _selectedRoleFilter,
                    hint: const Text('جميع الفئات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الفئات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'STUDENT', child: Text('طلاب فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'DELEGATE', child: Text('مناديب فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'TEACHER', child: Text('أساتذة فقط', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedRoleFilter = val);
                      _loadCodes();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Status Filter
                  DropdownButton<String?>(
                    key: const Key('code_status_filter'),
                    value: _selectedStatusFilter,
                    hint: const Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'ACTIVE', child: Text('متاح للتفعيل', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'USED', child: Text('تم التفعيل', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'EXPIRED', child: Text('منتهي', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'REVOKED', child: Text('ملغي', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedStatusFilter = val);
                      _loadCodes();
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
                      onPressed: _loadCodes,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_codes.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد رموز تفعيل مطابقة لمعايير البحث والتصفية',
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
                                    DataColumn(label: Text('رمز التفعيل (Code)', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المستخدم المستهدف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الفئة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('تاريخ الانتهاء', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الجهاز المقترن', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_codes.length, (index) {
                                    final code = _codes[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SelectableText(
                                                code.code,
                                                style: const TextStyle(
                                                  fontFamily: 'RobotoMono',
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
                                                  color: AdminTheme.primary,
                                                  letterSpacing: 1.2,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              IconButton(
                                                icon: const Icon(Icons.copy_rounded, size: 15, color: AdminTheme.neutral),
                                                tooltip: 'نسخ الرمز',
                                                onPressed: () => _copyToClipboard(code.code),
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(code.targetUserName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                                              Text('${code.targetUserNumber} • ${code.departmentName}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: code.targetRole == 'DELEGATE'
                                                  ? AdminTheme.secondary.withValues(alpha: 0.15)
                                                  : code.targetRole == 'TEACHER'
                                                      ? AdminTheme.primaryLight.withValues(alpha: 0.15)
                                                      : AdminTheme.neutralLight,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              code.targetRoleArabic,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: code.targetRole == 'DELEGATE'
                                                    ? AdminTheme.secondary
                                                    : code.targetRole == 'TEACHER'
                                                        ? AdminTheme.primaryDark
                                                        : AdminTheme.neutral,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            '${code.expiresAt.year}-${code.expiresAt.month.toString().padLeft(2, '0')}-${code.expiresAt.day.toString().padLeft(2, '0')}',
                                            style: TextStyle(
                                              fontFamily: 'RobotoMono',
                                              fontSize: 12,
                                              color: code.isExpired ? AdminTheme.error : AdminTheme.textPrimary,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          code.boundDeviceModel != null
                                              ? Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(Icons.phonelink_lock_rounded, size: 15, color: AdminTheme.success),
                                                    const SizedBox(width: 4),
                                                    Text(code.boundDeviceModel!, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                                                  ],
                                                )
                                              : const Text('غير مقترن بعد', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textMuted)),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: code.isUsed
                                                  ? AdminTheme.secondary.withValues(alpha: 0.15)
                                                  : code.isUsable
                                                      ? AdminTheme.successLight
                                                      : AdminTheme.errorLight,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              code.statusArabic,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: code.isUsed
                                                    ? AdminTheme.secondary
                                                    : code.isUsable
                                                        ? AdminTheme.success
                                                        : AdminTheme.error,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          code.status == CodeStatus.active
                                              ? IconButton(
                                                  icon: const Icon(Icons.block_rounded, size: 18, color: AdminTheme.error),
                                                  tooltip: 'إلغاء الرمز',
                                                  onPressed: () => _handleRevoke(code),
                                                )
                                              : const SizedBox.shrink(),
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
                child: Icon(icon, size: 20),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                    Text(
                      value,
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: color),
                    ),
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
