import 'package:flutter/material.dart';

import '../models/payer.dart';
import '../models/revenue_type.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../utils/dialogs.dart';
import '../utils/formatters.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

/// Screen 10: Revenue Manager issues a bill.
class IssueBillScreen extends StatefulWidget {
  final Payer? payer;

  const IssueBillScreen({super.key, this.payer});

  @override
  State<IssueBillScreen> createState() => _IssueBillScreenState();
}

class _IssueBillScreenState extends State<IssueBillScreen> {
  final _service = RevenueService.instance;
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _amount = TextEditingController();
  final _dueDate = TextEditingController();

  Payer? _payer;
  RevenueType? _type;
  DateTime? _due;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _payer = widget.payer;
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _dueDate.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? now.add(const Duration(days: 30)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() {
        _due = picked;
        _dueDate.text = fmtDate(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(
        double.parse(_amount.text.trim()).toStringAsFixed(2));
    setState(() => _saving = true);
    try {
      final bill = await _service.createBill(
        _payer!,
        _type!,
        _description.text.trim(),
        amount,
        _due!,
      );
      if (!mounted) return;
      showMessage(context,
          'Bill ${bill.id} issued to ${_payer!.name}: ${money(amount)}');
      Navigator.pushReplacementNamed(context, AppRoutes.billDetail,
          arguments: bill);
    } on ArgumentError catch (error) {
      if (!mounted) return;
      showMessage(context, error.message.toString(), error: true);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Failed to issue bill: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final payers = [..._service.payers]
      ..sort((a, b) => a.name.compareTo(b.name));
    return Scaffold(
      appBar: AppBar(title: const Text('Issue a bill')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  DropdownButtonFormField<Payer>(
                    initialValue: _payer,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Payer',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: payers
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text('${p.id}  ${p.name}',
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (p) => setState(() => _payer = p),
                    validator: (p) => p == null ? 'Select a payer' : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<RevenueType>(
                    initialValue: _type,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Revenue type',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: RevenueType.values
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.label),
                            ))
                        .toList(),
                    onChanged: (t) => setState(() => _type = t),
                    validator: (t) =>
                        t == null ? 'Select a revenue type' : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _description,
                    label: 'Description',
                    hint: 'Stall dues - current month',
                    icon: Icons.notes,
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter a description'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _amount,
                    label: 'Amount due (NLe)',
                    icon: Icons.attach_money,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      if (n == null) return 'Enter the amount as a number';
                      if (n <= 0) return 'Amount must be greater than 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _dueDate,
                    label: 'Due date',
                    icon: Icons.event,
                    readOnly: true,
                    onTap: _pickDate,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Choose a due date'
                        : null,
                  ),
                  const SizedBox(height: 22),
                  AppButton(
                    label: _saving ? 'Issuing bill...' : 'Issue bill',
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
