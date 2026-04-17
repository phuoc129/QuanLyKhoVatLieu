import 'package:flutter/material.dart';

import '../core/app_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin});

  final Future<bool> Function(String username, String password) onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();

  String usernameError = '';
  String passwordError = '';
  String authError = '';
  bool isLoading = false;

  @override
  void dispose() {
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF5FD), Color(0xFFFFFFFF), Color(0xFFEFF3F9)],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 18,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.warehouse_outlined,
                          color: AppColors.primaryForeground,
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Quản lý kho',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Vật liệu xây dựng',
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: usernameCtrl,
                        enabled: !isLoading,
                        decoration: InputDecoration(
                          labelText: 'Tên tài khoản',
                          hintText: 'admin',
                          errorText: usernameError.isEmpty
                              ? null
                              : usernameError,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: passwordCtrl,
                        enabled: !isLoading,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu',
                          hintText: '••••••••',
                          errorText: passwordError.isEmpty
                              ? null
                              : passwordError,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (authError.isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE9EE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            authError,
                            style: const TextStyle(
                              color: AppColors.destructive,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: isLoading ? null : _submit,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primaryForeground,
                                  ),
                                )
                              : const Icon(Icons.login_rounded, size: 18),
                          label: Text(
                            isLoading ? 'Đang đăng nhập...' : 'Đăng nhập',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '© 2026 Hệ thống quản lý kho. All rights reserved.',
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() {
      usernameError = _validateUsername(usernameCtrl.text.trim());
      passwordError = _validatePassword(passwordCtrl.text);
      authError = '';
    });

    if (usernameError.isNotEmpty || passwordError.isNotEmpty) {
      return;
    }

    setState(() => isLoading = true);
    final success = await widget.onLogin(
      usernameCtrl.text.trim(),
      passwordCtrl.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      isLoading = false;
      if (!success) {
        authError =
            'Dang nhap that bai. Vui long kiem tra lai tai khoan/mat khau.';
      }
    });
  }

  static String _validateUsername(String value) {
    if (value.isEmpty) {
      return 'Tên tài khoản không được để trống';
    }
    if (value.length < 3) {
      return 'Tên tài khoản phải có ít nhất 3 ký tự';
    }
    return '';
  }

  static String _validatePassword(String value) {
    if (value.isEmpty) {
      return 'Mật khẩu không được để trống';
    }
    if (value.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }
    return '';
  }
}
