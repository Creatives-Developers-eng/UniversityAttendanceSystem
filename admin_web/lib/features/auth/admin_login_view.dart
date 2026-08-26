import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'auth_controller.dart';

/// AdminLoginView: Secure Admin Portal Login Interface for University Attendance System
class AdminLoginView extends StatefulWidget {
  final AuthController? authController;
  final VoidCallback? onLoginSuccess;

  const AdminLoginView({
    super.key,
    this.authController,
    this.onLoginSuccess,
  });

  @override
  State<AdminLoginView> createState() => _AdminLoginViewState();
}

class _AdminLoginViewState extends State<AdminLoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'admin@university.edu');
  final _passwordController = TextEditingController(text: 'password123');
  bool _obscurePassword = true;
  bool _rememberMe = true;
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = widget.authController ?? AuthController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _authController.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (success && mounted) {
      widget.onLoginSuccess?.call();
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
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                side: const BorderSide(color: AdminTheme.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AdminTheme.spacingXL),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // University Header & Brand
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AdminTheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            size: 36,
                            color: AdminTheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingMD),

                      const Text(
                        'نظام الحضور الجامعي الذكي',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingXXS),
                      const Text(
                        'بوابة تسجيل الدخول المركزية للعمادة وإدارة النظام',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingXL),

                      // Error Alert Banner (if error exists)
                      ListenableBuilder(
                        listenable: _authController,
                        builder: (context, _) {
                          if (_authController.errorMessage == null) {
                            return const SizedBox.shrink();
                          }
                          return Container(
                            margin: const EdgeInsets.only(bottom: AdminTheme.spacingMD),
                            padding: const EdgeInsets.all(AdminTheme.spacingSM),
                            decoration: BoxDecoration(
                              color: AdminTheme.errorLight,
                              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              border: Border.all(color: AdminTheme.error.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: AdminTheme.error,
                                  size: 20,
                                ),
                                const SizedBox(width: AdminTheme.spacingXS),
                                Expanded(
                                  child: Text(
                                    _authController.errorMessage!,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AdminTheme.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      // Email Field
                      const Text(
                        'البريد الإلكتروني الأكاديمي',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingXXS),
                      TextFormField(
                        key: const Key('email_input'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          hintText: 'admin@university.edu',
                          prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            borderSide: const BorderSide(color: AdminTheme.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AdminTheme.spacingMD,
                            vertical: AdminTheme.spacingSM,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال البريد الإلكتروني';
                          }
                          if (!value.contains('@')) {
                            return 'صيغة البريد الإلكتروني غير صحيحة';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AdminTheme.spacingMD),

                      // Password Field
                      const Text(
                        'كلمة المرور',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingXXS),
                      TextFormField(
                        key: const Key('password_input'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                            borderSide: const BorderSide(color: AdminTheme.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AdminTheme.spacingMD,
                            vertical: AdminTheme.spacingSM,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال كلمة المرور';
                          }
                          if (value.length < 6) {
                            return 'كلمة المرور يجب أن لا تقل عن 6 خانات';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AdminTheme.spacingSM),

                      // Remember Me & Forgot Password Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: InkWell(
                              onTap: () => setState(() => _rememberMe = !_rememberMe),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: AdminTheme.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (val) {
                                        setState(() {
                                          _rememberMe = val ?? true;
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AdminTheme.spacingXXS),
                                  const Flexible(
                                    child: Text(
                                      'تذكر تسجيل الدخول',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 12,
                                        color: AdminTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {},
                            child: const Text(
                              'نسيت كلمة المرور؟',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                color: AdminTheme.primaryLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AdminTheme.spacingLG),

                      // Submit Button with Loading Spinner
                      ListenableBuilder(
                        listenable: _authController,
                        builder: (context, _) {
                          final isLoading = _authController.isLoading;
                          return ElevatedButton(
                            key: const Key('login_submit_btn'),
                            onPressed: isLoading ? null : _handleSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AdminTheme.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                              ),
                              elevation: 0,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.login_rounded, size: 18),
                                      SizedBox(width: AdminTheme.spacingXS),
                                      Text(
                                        'تسجيل الدخول إلى اللوحة',
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
