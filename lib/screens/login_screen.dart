import 'package:flutter/material.dart';

import '../models/user.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/supabase_setup_sheet.dart';

/// Screen 2: professional sign-in & staff registration with Supabase Auth support.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _fullName = TextEditingController();
  final _email = TextEditingController();

  bool _isSignUp = false;
  bool _hidePassword = true;
  bool _submitting = false;
  Role _signUpRole = Role.collector;
  String? _errorText;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _fullName.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final service = RevenueService.instance;
    final AuthResult result;

    if (_isSignUp) {
      result = await service.signUp(
        fullName: _fullName.text,
        username: _identifier.text,
        email: _email.text,
        password: _password.text,
        role: _signUpRole,
      );
    } else {
      result = await service.signIn(_identifier.text, _password.text);
    }

    if (!mounted) return;
    setState(() => _submitting = false);

    if (result.requiresEmailConfirmation) {
      showMessage(
        context,
        'Account created! Check your email to confirm, then sign in.',
      );
      setState(() => _isSignUp = false);
      return;
    }

    if (result.ok) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      setState(() => _errorText = result.error ?? 'Authentication failed.');
    }
  }

  void _fillDemo(String user, String pass) {
    setState(() {
      _isSignUp = false;
      _errorText = null;
      _identifier.text = user;
      _password.text = pass;
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final isCloud = service.isSupabaseMode;
          return SingleChildScrollView(
            child: Column(
              children: [
                // Branded gradient hero header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(22, topPad + 18, 22, 28),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.primaryDark, AppTheme.primary],
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'FREETOWN CITY COUNCIL',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => showSupabaseSetupSheet(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isCloud
                                        ? Icons.cloud_done_rounded
                                        : Icons.settings_ethernet_rounded,
                                    color: AppTheme.gold,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isCloud ? 'Supabase Live' : 'Supabase Setup',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Image.asset('assets/images/logo.png',
                            width: 62, height: 62),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'FCC RevTrack',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Municipal Revenue Collection & Tracking',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                // Main auth card
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Sign In / Create Account segmented switch
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      _AuthModeTab(
                                        label: 'Sign In',
                                        selected: !_isSignUp,
                                        onTap: () => setState(() {
                                          _isSignUp = false;
                                          _errorText = null;
                                        }),
                                      ),
                                      _AuthModeTab(
                                        label: 'Create Account',
                                        selected: _isSignUp,
                                        onTap: () => setState(() {
                                          _isSignUp = true;
                                          _errorText = null;
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),

                                if (_isSignUp) ...[
                                  AppTextField(
                                    controller: _fullName,
                                    label: 'Full name',
                                    hint: 'Aminata Kamara',
                                    icon: Icons.badge_outlined,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        (v == null || v.trim().length < 3)
                                            ? 'Enter your full name'
                                            : null,
                                  ),
                                  const SizedBox(height: 14),
                                  AppTextField(
                                    controller: _email,
                                    label: 'Staff email',
                                    hint: 'officer@fcc.gov.sl',
                                    icon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) {
                                      final val = v?.trim() ?? '';
                                      if (!val.contains('@') ||
                                          !val.contains('.')) {
                                        return 'Enter a valid email address';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                AppTextField(
                                  controller: _identifier,
                                  label: _isSignUp
                                      ? 'Username'
                                      : 'Username or Email',
                                  hint: _isSignUp
                                      ? 'akamara'
                                      : 'admin or admin@fcc.gov.sl',
                                  icon: Icons.person_outline,
                                  textInputAction: TextInputAction.next,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Enter your username'
                                          : null,
                                ),
                                const SizedBox(height: 14),

                                AppTextField(
                                  controller: _password,
                                  label: 'Password',
                                  icon: Icons.lock_outline,
                                  obscureText: _hidePassword,
                                  suffix: IconButton(
                                    icon: Icon(_hidePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined),
                                    onPressed: () => setState(
                                        () => _hidePassword = !_hidePassword),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Enter your password';
                                    }
                                    if (v.trim().length < 6) {
                                      return 'Minimum 6 characters';
                                    }
                                    return null;
                                  },
                                ),

                                if (_isSignUp) ...[
                                  const SizedBox(height: 14),
                                  DropdownButtonFormField<Role>(
                                    initialValue: _signUpRole,
                                    decoration: const InputDecoration(
                                      labelText: 'Staff role',
                                      prefixIcon:
                                          Icon(Icons.admin_panel_settings_outlined),
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: Role.collector,
                                        child: Text('Revenue Collector'),
                                      ),
                                      DropdownMenuItem(
                                        value: Role.admin,
                                        child: Text('Revenue Manager'),
                                      ),
                                    ],
                                    onChanged: (r) {
                                      if (r != null) {
                                        setState(() => _signUpRole = r);
                                      }
                                    },
                                  ),
                                ],

                                if (_errorText != null) ...[
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppTheme.danger
                                          .withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppTheme.danger
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.error_outline,
                                            color: AppTheme.danger, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _errorText!,
                                            style: const TextStyle(
                                              color: AppTheme.danger,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 18),
                                AppButton(
                                  label: _submitting
                                      ? 'Please wait...'
                                      : (_isSignUp
                                          ? 'Create staff account'
                                          : 'Sign in'),
                                  icon: _submitting
                                      ? Icons.hourglass_top_rounded
                                      : (_isSignUp
                                          ? Icons.person_add_alt_1_rounded
                                          : Icons.login_rounded),
                                  onPressed: _submitting ? null : _submit,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),
                      // Quick demo accounts card
                      Card(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Quick Staff Demo Accounts',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                      color: AppTheme.ink,
                                    ),
                                  ),
                                  Text(
                                    'Tap to fill',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ListTile(
                              dense: true,
                              leading: const CircleAvatar(
                                radius: 16,
                                backgroundColor: AppTheme.primarySoft,
                                child: Icon(Icons.admin_panel_settings,
                                    color: AppTheme.primary, size: 18),
                              ),
                              title: const Text('Revenue Manager',
                                  style: TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: const Text('admin / admin123'),
                              trailing: const Icon(Icons.arrow_forward_ios,
                                  size: 13, color: AppTheme.muted),
                              onTap: () => _fillDemo('admin', 'admin123'),
                            ),
                            const Divider(height: 1, indent: 16, endIndent: 16),
                            ListTile(
                              dense: true,
                              leading: const CircleAvatar(
                                radius: 16,
                                backgroundColor: AppTheme.goldSoft,
                                child: Icon(Icons.badge_outlined,
                                    color: AppTheme.ink, size: 18),
                              ),
                              title: const Text('Revenue Collector',
                                  style: TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: const Text('officer / officer123'),
                              trailing: const Icon(Icons.arrow_forward_ios,
                                  size: 13, color: AppTheme.muted),
                              onTap: () => _fillDemo('officer', 'officer123'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AuthModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AuthModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppTheme.primary : AppTheme.muted,
            ),
          ),
        ),
      ),
    );
  }
}
