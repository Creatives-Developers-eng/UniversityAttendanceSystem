import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/storage/app_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/student_profile.dart';
import '../services/student_service.dart';

/// Student Academic Profile and Digital University ID Card Screen
class StudentProfileView extends StatefulWidget {
  const StudentProfileView({super.key});

  @override
  State<StudentProfileView> createState() => _StudentProfileViewState();
}

class _StudentProfileViewState extends State<StudentProfileView> {
  final _studentService = StudentService();
  final _appStorage = AppStorage();
  bool _isLoading = true;
  StudentProfile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final profile = await _studentService.getStudentProfile();
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    await _appStorage.clearUserSession();
    if (mounted) {
      await Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.activation,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري تحميل الملف الشخصي والبطاقة الجامعية...');
    }

    if (_profile == null) {
      return const AppErrorWidget(message: 'تعذر تحميل بيانات الطالب');
    }

    final p = _profile!;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacingMD,
        vertical: AppSpacing.spacingMD,
      ),
      children: [
        // Digital University ID Card
        AppCard(
          backgroundColor: AppColors.primary,
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.spacingSM),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: AppSpacing.spacingSM),
                      const Text(
                        'البطاقة الجامعية الذكية',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacingSM, vertical: 2),
                    decoration: const BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: AppSpacing.roundedSM,
                    ),
                    child: const Text(
                      'طالب نظامي',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingLG),
              Text(
                p.fullName,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.spacingXS),
              Text(
                'الرقم الجامعي: ${p.studentNumber}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const Divider(color: Colors.white24, height: AppSpacing.spacingLG),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('القسم الأكاديمي', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white60)),
                      Text(p.departmentName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('السنة الدراسية', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white60)),
                      Text(p.academicYear, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingMD),

        // Device Security Binding Status Card
        AppCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.security_rounded, color: AppColors.primary, size: 22),
                  SizedBox(width: AppSpacing.spacingSM),
                  Text(
                    'أمان وتوثيق الهاتف الذكي',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingSM),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'حالة الجهاز:',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacingSM, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: AppSpacing.roundedSM,
                    ),
                    child: const Text(
                      'مرتبط وموثق رسمياً',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingSM),
              Text(
                'بصمة الجهاز: ${p.deviceIdentifier}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingMD),

        // University Regulations Notice
        AppCard(
          margin: EdgeInsets.zero,
          backgroundColor: AppColors.warning.withValues(alpha: 0.05),
          borderColor: AppColors.warning.withValues(alpha: 0.3),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 24),
              SizedBox(width: AppSpacing.spacingSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'لائحة شؤون الطلاب للحرمان الأكاديمي',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.spacingXS),
                    Text(
                      'وفقاً للائحة الجامعة، يحرم الطالب من دخول الاختبار النهائي للمقرر إذا تجاوزت نسبة غيابه 20% بدون عذر مقبول.',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingLG),

        // Logout Button
        AppButton(
          text: 'تسجيل الخروج من الجهاز',
          icon: Icons.logout_rounded,
          type: AppButtonType.outlined,
          onPressed: _handleLogout,
        ),
      ],
    );
  }
}
