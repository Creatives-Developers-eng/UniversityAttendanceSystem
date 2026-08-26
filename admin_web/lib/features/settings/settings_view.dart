import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/system_settings_model.dart';
import 'services/system_settings_service.dart';

/// SettingsView: Comprehensive System, Branding, Staff Management & Security Settings
class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> with SingleTickerProviderStateMixin {
  final _settingsService = SystemSettingsService();
  late TabController _tabController;

  // Branding Controllers
  late TextEditingController _univNameController;
  late TextEditingController _collegeNameController;
  late TextEditingController _subtitleController;
  late TextEditingController _academicYearController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  // Security Controllers
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _adminNameController = TextEditingController(text: 'د. مشعل الحاج (عميد الكلية)');
  final _adminEmailController = TextEditingController(text: 'admin@university.edu');

  bool _isSaving = false;
  String? _feedbackMessage;
  bool _isSuccessFeedback = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final current = _settingsService.currentSettings;

    _univNameController = TextEditingController(text: current.universityName);
    _collegeNameController = TextEditingController(text: current.collegeName);
    _subtitleController = TextEditingController(text: current.systemSubtitle);
    _academicYearController = TextEditingController(text: current.currentAcademicYear);
    _emailController = TextEditingController(text: current.deanshipEmail);
    _phoneController = TextEditingController(text: current.deanshipPhone);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _univNameController.dispose();
    _collegeNameController.dispose();
    _subtitleController.dispose();
    _academicYearController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _adminNameController.dispose();
    _adminEmailController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveBranding() async {
    setState(() {
      _isSaving = true;
      _feedbackMessage = null;
    });

    final success = await _settingsService.updateBranding(
      universityName: _univNameController.text,
      collegeName: _collegeNameController.text,
      systemSubtitle: _subtitleController.text,
      currentAcademicYear: _academicYearController.text,
      deanshipEmail: _emailController.text,
      deanshipPhone: _phoneController.text,
    );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isSuccessFeedback = success;
      _feedbackMessage = success
          ? 'تم حفظ وتحديث هوية وبيانات الجامعة بنجاح وتطبيقها في كافة أرجاء النظام'
          : 'فشل حفظ التعديلات، يرجى المحاولة لاحقاً';
    });
  }

  Future<void> _handleChangePassword() async {
    if (_newPasswordController.text.isEmpty || _currentPasswordController.text.isEmpty) {
      setState(() {
        _isSuccessFeedback = false;
        _feedbackMessage = 'يرجى إدخال كلمة المرور الحالية والجديدة';
      });
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() {
        _isSuccessFeedback = false;
        _feedbackMessage = 'كلمة المرور الجديدة وتأكيدها غير متطابقين';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _feedbackMessage = null;
    });

    final success = await _settingsService.changeAdminPassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isSuccessFeedback = success;
      _feedbackMessage = success
          ? 'تم تحديث كلمة مرور المشرف وحفظ بيانات الحساب بنجاح'
          : 'فشل تحديث كلمة المرور، يرجى التأكد من كلمة المرور الحالية';
    });

    if (success) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    }
  }

  void _showAddStaffDialog() {
    final usernameCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String selectedRole = 'DEANSHIP_OFFICER';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
          title: const Row(
            children: [
              Icon(Icons.person_add_alt_1_rounded, color: AdminTheme.primary),
              SizedBox(width: 8),
              Text('إضافة مشرف / موظف عمادة جديد',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: usernameCtrl,
                    decoration: InputDecoration(
                      labelText: 'اسم المستخدم للعمادة (Username)',
                      hintText: 'e.g. registrar_officer',
                      prefixIcon: const Icon(Icons.account_circle_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'الاسم الكامل',
                      hintText: 'e.g. أ. إبراهيم الشرعبي',
                      prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: InputDecoration(
                      labelText: 'البريد الإلكتروني الجامعي',
                      hintText: 'e.g. officer@university.edu',
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'كلمة المرور الأولية',
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    decoration: InputDecoration(
                      labelText: 'مستوى الصلاحية والمهمة',
                      labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'SUPER_ADMIN',
                        child: Text('مدير نظام كامل (Super Admin)', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                      ),
                      DropdownMenuItem(
                        value: 'DEANSHIP_OFFICER',
                        child: Text('مشرف شؤون العمادة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                      ),
                      DropdownMenuItem(
                        value: 'REGISTRAR',
                        child: Text('مسجل الكلية وتوليد الرموز', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                      ),
                      DropdownMenuItem(
                        value: 'AUDITOR',
                        child: Text('مدقق سجلات الحضور فقط', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedRole = val);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            ElevatedButton(
              onPressed: () async {
                if (usernameCtrl.text.isNotEmpty && nameCtrl.text.isNotEmpty && passCtrl.text.isNotEmpty) {
                  await _settingsService.addStaffUser(
                    username: usernameCtrl.text,
                    fullName: nameCtrl.text,
                    email: emailCtrl.text,
                    password: passCtrl.text,
                    role: selectedRole,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  setState(() {});
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('إضافة المشرف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Navigation Tabs
          Container(
            decoration: BoxDecoration(
              color: AdminTheme.surface,
              borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
              border: Border.all(color: AdminTheme.border),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AdminTheme.primary,
              unselectedLabelColor: AdminTheme.textSecondary,
              indicatorColor: AdminTheme.primary,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 14),
              unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
              tabs: const [
                Tab(
                  icon: Icon(Icons.account_balance_rounded),
                  text: 'هوية واسم الجامعة',
                ),
                Tab(
                  icon: Icon(Icons.admin_panel_settings_rounded),
                  text: 'إدارة مستخدمي ومشرفي العمادة',
                ),
                Tab(
                  icon: Icon(Icons.security_rounded),
                  text: 'أمان الحساب وكلمة المرور',
                ),
              ],
            ),
          ),

          if (_feedbackMessage != null) ...[
            const SizedBox(height: AdminTheme.spacingMD),
            Container(
              padding: const EdgeInsets.all(AdminTheme.spacingMD),
              decoration: BoxDecoration(
                color: _isSuccessFeedback ? AdminTheme.success.withValues(alpha: 0.1) : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                border: Border.all(
                  color: _isSuccessFeedback ? AdminTheme.success : Colors.red,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isSuccessFeedback ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                    color: _isSuccessFeedback ? AdminTheme.success : Colors.red,
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  Expanded(
                    child: Text(
                      _feedbackMessage!,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _isSuccessFeedback ? AdminTheme.success : Colors.red.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AdminTheme.spacingLG),

          // Tab Content Container
          SizedBox(
            height: 640,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildBrandingTab(),
                _buildStaffUsersTab(),
                _buildSecurityTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 1. University & Branding Customization Tab
  Widget _buildBrandingTab() {
    return ValueListenableBuilder<SystemSettingsModel>(
      valueListenable: _settingsService.settingsNotifier,
      builder: (context, settings, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Edit Form
            Expanded(
              flex: 3,
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                  side: const BorderSide(color: AdminTheme.border),
                ),
                color: AdminTheme.surface,
                child: Padding(
                  padding: const EdgeInsets.all(AdminTheme.spacingLG),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.edit_note_rounded, color: AdminTheme.primary),
                          SizedBox(width: 8),
                          Text(
                            'تخصيص البيانات الرسمية للمؤسسة الجامعية',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'يتم تطبيق هذا الاسم والشعار في كافة واجهات النظام، التقارير الصادرة، وتطبيقات الهواتف',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _univNameController,
                              decoration: InputDecoration(
                                labelText: 'اسم الجامعة الرسمي',
                                hintText: 'e.g. جامعة المستقبل / جامعة صنعاء',
                                prefixIcon: const Icon(Icons.account_balance_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                              ),
                            ),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: TextFormField(
                              controller: _collegeNameController,
                              decoration: InputDecoration(
                                labelText: 'اسم الكلية / العمادة',
                                hintText: 'e.g. كلية علوم الحاسوب وتقنية المعلومات',
                                prefixIcon: const Icon(Icons.domain_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AdminTheme.spacingMD),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _subtitleController,
                              decoration: InputDecoration(
                                labelText: 'عنوان ووصف النظام',
                                hintText: 'e.g. نظام الحضور والتحضير الأكاديمي الذكي',
                                prefixIcon: const Icon(Icons.subtitles_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                              ),
                            ),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: TextFormField(
                              controller: _academicYearController,
                              decoration: InputDecoration(
                                labelText: 'العام الأكاديمي الافتراضي',
                                hintText: 'e.g. 2025-2026',
                                prefixIcon: const Icon(Icons.calendar_month_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AdminTheme.spacingMD),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _emailController,
                              decoration: InputDecoration(
                                labelText: 'البريد الرسمي للعمادة',
                                hintText: 'deanship@university.edu',
                                prefixIcon: const Icon(Icons.email_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                              ),
                            ),
                          ),
                          const SizedBox(width: AdminTheme.spacingMD),
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              decoration: InputDecoration(
                                labelText: 'هاتف التواصل والدعم',
                                hintText: '+967 770 000 000',
                                prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.save_rounded, size: 18),
                          label: Text(_isSaving ? 'جاري الحفظ...' : 'حفظ وتحديث هوية الجامعة',
                              style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                          onPressed: _isSaving ? null : _handleSaveBranding,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminTheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AdminTheme.spacingLG),
            // Live Preview Card
            Expanded(
              flex: 2,
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                  side: const BorderSide(color: AdminTheme.border),
                ),
                color: AdminTheme.surface,
                child: Padding(
                  padding: const EdgeInsets.all(AdminTheme.spacingLG),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'معاينة حية لشعار وهوية النظام',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AdminTheme.spacingLG),
                      Container(
                        padding: const EdgeInsets.all(AdminTheme.spacingLG),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                          border: Border.all(color: AdminTheme.border),
                        ),
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 30,
                              backgroundColor: AdminTheme.primary,
                              child: Icon(Icons.account_balance_rounded, color: Colors.white, size: 32),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _univNameController.text.isEmpty ? 'جامعة المستقبل' : _univNameController.text,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _collegeNameController.text.isEmpty
                                  ? 'كلية علوم الحاسوب'
                                  : _collegeNameController.text,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                color: Color(0xFF94A3B8),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AdminTheme.primary.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'العام الجامعي: ${_academicYearController.text}',
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white70),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingLG),
                      const Text(
                        'هذه الهوية تظهر في الترويسة العلوية للوحة، تقارير الـ PDF المستخرجة، والكشوفات الرسمية.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 2. Deanship Admin & Staff Users Management Tab
  Widget _buildStaffUsersTab() {
    return ValueListenableBuilder<SystemSettingsModel>(
      valueListenable: _settingsService.settingsNotifier,
      builder: (context, settings, _) {
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
            side: const BorderSide(color: AdminTheme.border),
          ),
          color: AdminTheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(AdminTheme.spacingLG),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.group_outlined, color: AdminTheme.primary),
                            SizedBox(width: 8),
                            Text('حسابات مشرفي وموظفي العمادة',
                                style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        Text('إدارة المشرفين، وتعيين كلمات المرور، وتحديد مستويات الصلاحية للدخول',
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary)),
                      ],
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('إضافة مشرف جديد', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                      onPressed: _showAddStaffDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Expanded(
                  child: ListView.separated(
                    itemCount: settings.staffUsers.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final user = settings.staffUsers[idx];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: user.isActive ? AdminTheme.primary.withValues(alpha: 0.1) : Colors.grey.shade200,
                          child: Icon(
                            Icons.admin_panel_settings_outlined,
                            color: user.isActive ? AdminTheme.primary : Colors.grey,
                          ),
                        ),
                        title: Text(
                          user.fullName,
                          style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        subtitle: Text(
                          'اسم الدخول: ${user.username} | ${user.email} | ${user.roleArabic}',
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: user.isActive ? AdminTheme.success.withValues(alpha: 0.15) : const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                user.isActive ? 'نشط' : 'معطل',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: user.isActive ? AdminTheme.success : Colors.red,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: Icon(
                                user.isActive ? Icons.block_rounded : Icons.check_circle_outline_rounded,
                                color: user.isActive ? Colors.amber.shade800 : AdminTheme.success,
                                size: 20,
                              ),
                              tooltip: user.isActive ? 'تعطيل الحساب' : 'تفعيل الحساب',
                              onPressed: () async {
                                await _settingsService.toggleStaffUserStatus(user.id);
                                setState(() {});
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                              tooltip: 'حذف المشرف',
                              onPressed: () async {
                                await _settingsService.deleteStaffUser(user.id);
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 3. Security & Password Change Tab
  Widget _buildSecurityTab() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
        side: const BorderSide(color: AdminTheme.border),
      ),
      color: AdminTheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lock_reset_rounded, color: AdminTheme.primary),
                SizedBox(width: 8),
                Text('تغيير كلمة المرور وتحديث بيانات الحساب الحالي',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 4),
            const Text('قم بتحديث كلمة المرور لحماية حساب العمادة والنظام الأكاديمي',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary)),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _adminNameController,
                    decoration: InputDecoration(
                      labelText: 'اسم المسؤول الحالي',
                      prefixIcon: const Icon(Icons.person_outline, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                ),
                const SizedBox(width: AdminTheme.spacingMD),
                Expanded(
                  child: TextFormField(
                    controller: _adminEmailController,
                    decoration: InputDecoration(
                      labelText: 'البريد الإلكتروني الرسمي',
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            TextFormField(
              controller: _currentPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'كلمة المرور الحالية',
                hintText: '••••••••',
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
              ),
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _newPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'كلمة المرور الجديدة',
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.key_rounded, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                ),
                const SizedBox(width: AdminTheme.spacingMD),
                Expanded(
                  child: TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'تأكيد كلمة المرور الجديدة',
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.key_rounded, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.shield_rounded, size: 18),
                label: Text(_isSaving ? 'جاري التحديث...' : 'تحديث كلمة المرور والبيانات',
                    style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                onPressed: _isSaving ? null : _handleChangePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
