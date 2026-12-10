import 'package:flutter/material.dart';

import '../models/bill.dart';
import '../models/revenue_type.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/formatters.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/info_row.dart';

/// Screen 11: record a payment against an outstanding bill.
class RecordPaymentScreen extends StatefulWidget {
  final Bill? bill;

  const RecordPaymentScreen({super.key, this.bill});

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _service = RevenueService.instance;
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _notes = TextEditingController();

  Bill? _bill;
  String _paymentMethod = 'Cash';
  bool _saving = false;

  static const _methods = ['Cash', 'Mobile Money', 'Bank Transfer'];

  @override
  void initState() {
    super.initState();
    final b = widget.bill;
    if (b != null && !b.isPaid) _bill = b;
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final bill = _bill!;
    final amount =
        double.parse(double.parse(_amount.text.trim()).toStringAsFixed(2));

    final ok = await confirmDialog(
      context,
      title: 'Record payment',
      message:
          'Record ${money(amount)} ($_paymentMethod) from ${bill.payer.name}?',
      confirmLabel: 'Record',
    );
    if (!ok || !mounted) return;

    setState(() => _saving = true);
    try {
      final payment = await _service.recordPayment(
        bill,
        amount,
        _service.currentUser?.username ?? 'unknown',
        paymentMethod: _paymentMethod,
        notes: _notes.text.trim(),
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.receipt,
          arguments: payment);
    } on ArgumentError catch (error) {
      if (!mounted) return;
      showMessage(context, error.message.toString(), error: true);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Failed to record payment: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final outstanding = _service.outstandingBills;
    final bill = _bill;

    return Scaffold(
      appBar: AppBar(title: const Text('Record a payment')),
      body: outstanding.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'All bills are fully paid. There is nothing to collect.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            DropdownButtonFormField<Bill>(
                              initialValue: bill,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Select bill',
                                prefixIcon: Icon(Icons.description_outlined),
                              ),
                              items: outstanding
                                  .map((b) => DropdownMenuItem(
                                        value: b,
                                        child: Text(
                                          '${b.id} • ${b.payer.name} • ${money(b.balance)}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (b) => setState(() {
                                _bill = b;
                                _amount.clear();
                              }),
                              validator: (b) =>
                                  b == null ? 'Select a bill' : null,
                            ),
                            if (bill != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    InfoRow('Payer', bill.payer.name),
                                    InfoRow('Revenue type', bill.type.label),
                                    InfoRow('Due date', fmtDate(bill.dueDate)),
                                    InfoRow(
                                        'Amount due', money(bill.amountDue)),
                                    InfoRow(
                                        'Paid so far', money(bill.amountPaid)),
                                    InfoRow('Balance', money(bill.balance),
                                        bold: true),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: _amount,
                              label: 'Amount received (NLe)',
                              icon: Icons.payments_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              validator: (v) {
                                final b = _bill;
                                if (b == null) return 'Select a bill first';
                                final n = double.tryParse(v?.trim() ?? '');
                                if (n == null) {
                                  return 'Enter the amount as a number';
                                }
                                if (n <= 0) {
                                  return 'Amount must be greater than 0';
                                }
                                if (n > b.balance + 0.001) {
                                  return 'Cannot exceed balance (${money(b.balance)})';
                                }
                                return null;
                              },
                            ),
                            if (bill != null)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => setState(() => _amount.text =
                                      bill.balance.toStringAsFixed(2)),
                                  child: const Text('Pay full balance'),
                                ),
                              ),
                            const SizedBox(height: 8),
                            const Text(
                              'Payment method',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _methods
                                  .map(
                                    (m) => ChoiceChip(
                                      label: Text(m),
                                      selected: _paymentMethod == m,
                                      onSelected: (_) =>
                                          setState(() => _paymentMethod = m),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              controller: _notes,
                              label: 'Reference / notes (optional)',
                              hint: 'Orange Money Ref / Bank slip',
                              icon: Icons.note_alt_outlined,
                            ),
                            const SizedBox(height: 18),
                            AppButton(
                              label: _saving
                                  ? 'Recording payment...'
                                  : 'Record payment',
                              icon: Icons.check_rounded,
                              onPressed: _saving ? null : _save,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
