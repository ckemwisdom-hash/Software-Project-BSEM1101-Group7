import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

/// Screen 2: login form with validation.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final ok = RevenueService.instance
        .login(_username.text.trim(), _password.text.trim());
    if (ok) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      showMessage(context, 'Incorrect username or password.', error: true);
    }
  }

  void _fillDemo(String user, String pass) {
    setState(() {
      _username.text = user;
      _password.text = pass;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset('assets/images/logo.png',
                        width: 100, height: 100),
                    const SizedBox(height: 12),
                    const Text(
                      'Sign in',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Collect and track council revenue',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _username,
                      label: 'Username',
                      icon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter your username'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _password,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscureText: _hidePassword,
                      suffix: IconButton(
                        icon: Icon(_hidePassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Enter your password';
                        }
                        if (v.trim().length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Log in',
                      icon: Icons.login,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 24),
                    Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Demo accounts (tap to fill)',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.admin_panel_settings),
                            title: const Text('Revenue Manager'),
                            subtitle: const Text('admin / admin123'),
                            onTap: () => _fillDemo('admin', 'admin123'),
                          ),
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.badge),
                            title: const Text('Revenue Collector'),
                            subtitle: const Text('officer / officer123'),
                            onTap: () => _fillDemo('officer', 'officer123'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
