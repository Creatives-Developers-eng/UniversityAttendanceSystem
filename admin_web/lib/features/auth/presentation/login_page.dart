import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/auth/auth_state.dart';

/// Admin Web Login Page Widget
/// Designed according to UI_UX_SYSTEM.md standards with RTL support, M3 aesthetics & HSL tokens
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Simulate network API authentication delay
    await Future.delayed(const Duration(milliseconds: 800));

    // For demonstration, mock validation
    if (_emailController.text.trim().isNotEmpty && _passwordController.text.isNotEmpty) {
      AdminAuthState.instance.login(
        token: 'mock_jwt_token_admin_12345',
        email: _emailController.text.trim(),
      );
      if (mounted) {
        context.go('/dashboard');
      }
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'بيانات الدخول غير صحيحة، يرجى إعادة المحاولة';
      });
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
                  color: Colors.black.withOpacity(0.08),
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
                  // Logo & Icon Badge
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AdminTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                        boxShadow: [
                          BoxShadow(
                            color: AdminTheme.primary.withOpacity(0.3),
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

                  // Error Banner State
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AdminTheme.spacingMD),
                      decoration: BoxDecoration(
                        color: AdminTheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                        border: Border.all(color: AdminTheme.error.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: AdminTheme.error, size: 20),
                          const SizedBox(width: AdminTheme.spacingSM),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AdminTheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AdminTheme.spacingLG),
                  ],

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      hintText: 'admin@university.edu.ye',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال البريد الإلكتروني';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AdminTheme.spacingLG),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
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

                  // Submit Login Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      ),
                    ),
                    child: _isLoading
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

                  // Demo Login Hint
                  OutlinedButton.icon(
                    onPressed: () {
                      _emailController.text = 'admin@university.edu.ye';
                      _passwordController.text = 'Admin@123456';
                      _handleLogin();
                    },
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
