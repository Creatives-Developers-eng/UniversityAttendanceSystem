import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../auth_controller.dart';

/// Admin Web Authentication View Widget
/// Implements Material Design 3, Full RTL Arabic support & 5 System States
class AdminLoginView extends StatefulWidget {
  final AuthController? controller;

  const AdminLoginView({
    super.key,
    this.controller,
  });

  @override
  State<AdminLoginView> createState() => _AdminLoginViewState();
}

class _AdminLoginViewState extends State<AdminLoginView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AuthController _authController;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _authController = widget.controller ?? AuthController();
    _authController.addListener(_onAuthStateChanged);
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthStateChanged);
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onAuthStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _handleLoginSubmit({bool isDemo = false}) async {
    if (!isDemo && !_formKey.currentState!.validate()) return;

    final String username = _usernameController.text.trim();
    final String password = _passwordController.text;

    final bool success = await _authController.login(
      username: username.isNotEmpty ? username : 'admin@university.edu.ye',
      password: password.isNotEmpty ? password : 'Admin@123456',
      isDemoMode: isDemo,
    );

    if (success && mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AdminTheme.spacingLG),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(AdminTheme.spacingXL),
            decoration: BoxDecoration(
              color: AdminTheme.surface,
              borderRadius: BorderRadius.circular(AdminTheme.radiusXL),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: AdminTheme.border),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo & Icon Header Badge
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AdminTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                        boxShadow: [
                          BoxShadow(
                            color: AdminTheme.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: AdminTheme.spacingLG),

                  // Header Titles
                  const Text(
                    'تسجيل الدخول - لوحة العمادة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AdminTheme.spacingXS),
                  const Text(
                    'نظام الحضور الجامعي الذكي المركزي',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AdminTheme.spacingXL),

                  // State 3 & 4: Error State Banner & Retry Option
                  if (_authController.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AdminTheme.spacingMD),
                      decoration: BoxDecoration(
                        color: AdminTheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        border: Border.all(color: AdminTheme.error.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: AdminTheme.error, size: 20),
                          const SizedBox(width: AdminTheme.spacingSM),
                          Expanded(
                            child: Text(
                              _authController.errorMessage!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AdminTheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded, color: AdminTheme.error, size: 18),
                            onPressed: () => _handleLoginSubmit(),
                            tooltip: 'إعادة المحاولة',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AdminTheme.spacingLG),
                  ],

                  // Username / Email Input Field
                  TextFormField(
                    controller: _usernameController,
                    enabled: !_authController.isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'اسم المستخدم / البريد الإلكتروني',
                      hintText: 'admin@university.edu.ye',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال اسم المستخدم أو البريد الإلكتروني';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AdminTheme.spacingLG),

                  // Password Input Field
                  TextFormField(
                    controller: _passwordController,
                    enabled: !_authController.isLoading,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'كلمة المرور',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AdminTheme.spacingXL),

                  // State 1 & 5: Submit Button with Loading Indicator
                  ElevatedButton(
                    onPressed: _authController.isLoading ? null : () => _handleLoginSubmit(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      ),
                    ),
                    child: _authController.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'تسجيل الدخول',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),

                  const SizedBox(height: AdminTheme.spacingLG),

                  // Quick Demo Login Button
                  OutlinedButton.icon(
                    onPressed: _authController.isLoading ? null : () => _handleLoginSubmit(isDemo: true),
                    icon: const Icon(Icons.flash_on_rounded, size: 18),
                    label: const Text('دخول تجريبي سريع'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminTheme.primary,
                      side: const BorderSide(color: AdminTheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
