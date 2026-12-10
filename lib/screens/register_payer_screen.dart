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
  final _business = TextEditingController();
  final _address = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _ward.dispose();
    _business.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final payer = await RevenueService.instance.addPayer(
        _name.text.trim(),
        _phone.text.trim(),
        int.parse(_ward.text.trim()),
        businessName: _business.text.trim(),
        address: _address.text.trim(),
      );
      if (!mounted) return;
      showMessage(context, 'Registered ${payer.id} - ${payer.name}');
      Navigator.pushReplacementNamed(context, AppRoutes.payerDetail,
          arguments: payer);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Could not register payer: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register a payer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    controller: _name,
                    label: 'Full name',
                    hint: 'Kem Conteh',
                    icon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return 'Enter the full name';
                      if (value.length < 3) return 'Name is too short';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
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
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _ward,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Ward number',
                      hintText: '5',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null) return 'Enter the ward number';
                      if (n < 1) return 'Ward number must be at least 1';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _business,
                    label: 'Business / Stall name (optional)',
                    hint: 'Victoria Park Stall 14',
                    icon: Icons.storefront_outlined,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _address,
                    label: 'Street / Market location (optional)',
                    hint: '18 Siaka Stevens Street',
                    icon: Icons.map_outlined,
                  ),
                  const SizedBox(height: 22),
                  AppButton(
                    label: _saving ? 'Saving payer...' : 'Save payer',
                    icon: Icons.check_rounded,
                    onPressed: _saving ? null : _save,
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
