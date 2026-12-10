import 'package:flutter/material.dart';

import '../config/supabase_config.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import 'app_button.dart';
import 'app_text_field.dart';

Future<void> showSupabaseSetupSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => const _SupabaseSetupSheet(),
  );
}

class _SupabaseSetupSheet extends StatefulWidget {
  const _SupabaseSetupSheet();

  @override
  State<_SupabaseSetupSheet> createState() => _SupabaseSetupSheetState();
}

class _SupabaseSetupSheetState extends State<_SupabaseSetupSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlCtrl;
  late final TextEditingController _keyCtrl;
  bool _saving = false;
  String? _statusMsg;
  bool _statusOk = false;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: SupabaseConfig.url);
    _keyCtrl = TextEditingController(text: SupabaseConfig.anonKey);
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _statusMsg = null;
    });

    final result = await RevenueService.instance
        .connectSupabase(_urlCtrl.text, _keyCtrl.text);

    if (!mounted) return;
    setState(() {
      _saving = false;
      _statusOk = result.ok;
      _statusMsg = result.message;
    });

    if (result.ok) {
      showMessage(context, 'Supabase connected successfully!');
      Navigator.pop(context);
    }
  }

  Future<void> _useDemo() async {
    setState(() => _saving = true);
    await RevenueService.instance.switchToDemoMode();
    if (!mounted) return;
    setState(() => _saving = false);
    showMessage(context, 'Switched to Local Demo Mode');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isCloud = RevenueService.instance.isSupabaseMode;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.cloud_sync_rounded,
                        color: AppTheme.primary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Supabase Backend Setup',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.ink,
                          ),
                        ),
                        Text(
                          'Connect your project URL & Anon Key',
                          style: TextStyle(fontSize: 13, color: AppTheme.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: const Text(
                  '1. Run supabase/schema.sql and supabase/seed.sql in your Supabase SQL Editor.\n'
                  '2. Paste your Project URL and Anon Key below to enable live cloud sync & Supabase Auth.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.ink,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _urlCtrl,
                label: 'Supabase Project URL',
                hint: 'https://your-project.supabase.co',
                icon: Icons.link_rounded,
                keyboardType: TextInputType.url,
                validator: (v) {
                  final val = v?.trim() ?? '';
                  if (!val.startsWith('https://') && !val.startsWith('http://')) {
                    return 'Must start with https://';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _keyCtrl,
                label: 'Supabase Anon Public Key',
                hint: 'eyJhbGciOiJIUzI1NiIsInR5cCI6...',
                icon: Icons.vpn_key_outlined,
                validator: (v) => (v == null || v.trim().length < 20)
                    ? 'Enter your Supabase anon key'
                    : null,
              ),
              if (_statusMsg != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _statusOk
                        ? AppTheme.success.withValues(alpha: 0.1)
                        : AppTheme.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _statusOk ? AppTheme.success : AppTheme.danger,
                    ),
                  ),
                  child: Text(
                    _statusMsg!,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: _statusOk ? AppTheme.success : AppTheme.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              AppButton(
                label: _saving ? 'Connecting...' : 'Test & Connect Supabase',
                icon: Icons.cloud_done_outlined,
                onPressed: _saving ? null : _connect,
              ),
              if (isCloud) ...[
                const SizedBox(height: 10),
                AppButton(
                  label: 'Switch to Local Demo Mode',
                  icon: Icons.offline_bolt_outlined,
                  outlined: true,
                  onPressed: _saving ? null : _useDemo,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
