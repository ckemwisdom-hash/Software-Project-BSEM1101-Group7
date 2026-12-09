import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../utils/dialogs.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

/// Screen 8: form to register a new payer.
class RegisterPayerScreen extends StatefulWidget {
  const RegisterPayerScreen({super.key});

  @override
  State<RegisterPayerScreen> createState() => _RegisterPayerScreenState();
}

class _RegisterPayerScreenState extends State<RegisterPayerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _ward = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _ward.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final payer = RevenueService.instance.addPayer(
      _name.text.trim(),
      _phone.text.trim(),
      int.parse(_ward.text.trim()),
    );
    showMessage(context, 'Registered ${payer.id} - ${payer.name}');
    // Replace this form with the new payer's page so a bill can follow.
    Navigator.pushReplacementNamed(context, AppRoutes.payerDetail,
        arguments: payer);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register a payer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                controller: _name,
                label: 'Full name',
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return 'Enter the full name';
                  if (value.length < 3) return 'Name is too short';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'Phone number',
                hint: '076-555-0101',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) return 'Enter the phone number';
                  if (!RegExp(r'^[0-9+\- ]{8,15}$').hasMatch(value)) {
                    return 'Use 8 to 15 digits (for example 076-555-0101)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ward,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Ward number',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null) return 'Enter the ward number';
                  if (n < 1) return 'Ward number must be at least 1';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Save payer',
                icon: Icons.check,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
