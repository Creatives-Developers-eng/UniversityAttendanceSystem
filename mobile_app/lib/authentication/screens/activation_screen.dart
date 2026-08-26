import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../guards/role_guard.dart';
import '../models/device_activation_dto.dart';
import '../services/device_binding_service.dart';

import '../../core/network/backend_discovery_service.dart';

/// Device Activation & Code Verification Screen
class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final _codeController = TextEditingController();
  final _bindingService = DeviceBindingService();
  final _discoveryService = BackendDiscoveryService();
  bool _isLoading = false;
  String? _errorMessage;
  String? _discoveryStatus;

  @override
  void initState() {
    super.initState();
    _autoDiscover();
  }

  Future<void> _autoDiscover() async {
    setState(() {
      _discoveryStatus = 'جاري فحص الشبكة لاكتشاف خادم العمادة تلقائياً...';
    });
    final result = await _discoveryService.discoverBackend();
    if (mounted) {
      setState(() {
        if (result.isFound && result.url != null) {
          _discoveryStatus = 'تم الاتصال بالخادم المركزي: ${result.url}';
        } else {
          _discoveryStatus = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleActivation([String? explicitCode]) async {
    final code = explicitCode ?? _codeController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _errorMessage = 'يرجى إدخال رمز التفعيل الأكاديمي المعتمد';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final dto = DeviceActivationDto(
      code: code,
      deviceIdentifier: 'PHONE-${DateTime.now().millisecondsSinceEpoch}',
      deviceFingerprint: 'FP-SHA256-ACADEMIC-DEVICE',
    );

    final result = await _bindingService.activateDevice(dto);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.isSuccess && result.session != null) {
      final targetRoute = RoleGuard.getHomeRouteForRole(result.session!.role);
      await Navigator.pushReplacementNamed(context, targetRoute);
    } else {
      setState(() {
        _errorMessage = result.errorMessage ?? 'فشل تفعيل الجهاز، يرجى مراجعة مسجل الكلية';
      });
    }
  }

  void _showServerConfigDialog() {
    final urlController = TextEditingController(text: ApiClient().baseUrl);
    bool isDiscovering = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMD)),
          title: const Row(
            children: [
              Icon(Icons.dns_rounded, color: AppColors.primary),
              SizedBox(width: 8),
              Text('إعدادات خادم العمادة', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'عنوان الخادم المركزي (Backend URL):',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  hintText: 'http://192.168.8.49:3000',
                  prefixIcon: Icon(Icons.link_rounded, color: AppColors.primary),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: isDiscovering
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.radar_rounded, size: 16),
                label: Text(
                  isDiscovering ? 'جاري الفحص التلقائي...' : '🔍 فحص واكتشاف تلقائي للشبكة',
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700),
                ),
                onPressed: isDiscovering
                    ? null
                    : () async {
                        setDialogState(() => isDiscovering = true);
                        final res = await _discoveryService.discoverBackend();
                        setDialogState(() => isDiscovering = false);
                        if (res.isFound && res.url != null) {
                          urlController.text = res.url!;
                        }
                      },
              ),
              const SizedBox(height: 8),
              const Text(
                'يكتشف النظام خادم العمادة تلقائياً بمجرد الاتصال بنفس شبكة الواي فاي أو نقطة الاتصال.',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            ElevatedButton(
              onPressed: () {
                final newUrl = urlController.text.trim();
                if (newUrl.isNotEmpty) {
                  ApiClient().setBaseUrl(newUrl);
                  setState(() {
                    _discoveryStatus = 'تم الاتصال بالخادم المركزي: $newUrl';
                  });
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم ضبط الخادم: ${ApiClient().baseUrl}', style: const TextStyle(fontFamily: 'Cairo')),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('حفظ وتطبيق', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفعيل الجهاز الجامعي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'إعدادات الخادم',
            onPressed: _showServerConfigDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.spacingLG),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.spacingLG),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.phonelink_lock_rounded,
                    size: 64,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.spacingLG),
                const Text(
                  'تفعيل وتوثيق الهاتف الذكي',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.spacingSM),
                const Text(
                  'أدخل رمز التفعيل المستلم من العمادة لربط حسابك الجامعي بهذا الجهاز بأمان',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.spacingLG),
                if (_discoveryStatus != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _discoveryStatus!.contains('تم الاتصال')
                          ? AppColors.success.withValues(alpha: 0.12)
                          : AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                      border: Border.all(
                        color: _discoveryStatus!.contains('تم الاتصال') ? AppColors.success : AppColors.primary,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _discoveryStatus!.contains('تم الاتصال') ? Icons.check_circle_rounded : Icons.radar_rounded,
                          color: _discoveryStatus!.contains('تم الاتصال') ? AppColors.success : AppColors.primary,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _discoveryStatus!,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _discoveryStatus!.contains('تم الاتصال') ? AppColors.success : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacingMD),
                ],
                AppCard(
                  child: Column(
                    children: [
                      TextField(
                        controller: _codeController,
                        keyboardType: TextInputType.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                        ),
                        decoration: InputDecoration(
                          hintText: 'ACT-XXXXXX',
                          errorText: _errorMessage,
                          prefixIcon: const Icon(Icons.key_rounded, color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spacingMD),
                      AppButton(
                        text: 'تفعيل وتوثيق الجهاز',
                        isLoading: _isLoading,
                        icon: Icons.check_circle_outline_rounded,
                        onPressed: () => _handleActivation(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
