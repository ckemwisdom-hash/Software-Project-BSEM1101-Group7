import 'package:flutter/material.dart';

import '../models/revenue_type.dart';

import '../models/bill.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../utils/dialogs.dart';
import '../utils/formatters.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/info_row.dart';

/// Screen 11: record a payment against an outstanding bill. An optional
/// [Bill] can be passed through route arguments to pre-select it.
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
  Bill? _bill;

  @override
  void initState() {
    super.initState();
    final b = widget.bill;
    if (b != null && !b.isPaid) _bill = b;
  }

  @override
  void dispose() {
    _amount.dispose();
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
      message: 'Record a payment of ${money(amount)} from ${bill.payer.name}?',
      confirmLabel: 'Record',
    );
    if (!ok || !mounted) return;

    try {
      final payment = _service.recordPayment(
          bill, amount, _service.currentUser?.username ?? 'unknown');
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.receipt,
          arguments: payment);
    } on ArgumentError catch (error) {
      if (!mounted) return;
      showMessage(context, error.message.toString(), error: true);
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
                child: Text('All bills are fully paid. There is nothing to collect.',
                    textAlign: TextAlign.center),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<Bill>(
                      initialValue: bill,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Bill',
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                      items: outstanding
                          .map((b) => DropdownMenuItem(
                                value: b,
                                child: Text(
                                  '${b.id}  ${b.payer.name}  ${money(b.balance)}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (b) => setState(() {
                        _bill = b;
                        _amount.clear();
                      }),
                      validator: (b) => b == null ? 'Select a bill' : null,
                    ),
                    if (bill != null) ...[
                      const SizedBox(height: 12),
                      Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              InfoRow('Payer', bill.payer.name),
                              InfoRow('Revenue type', bill.type.label),
                              InfoRow('Due date', fmtDate(bill.dueDate)),
                              InfoRow('Amount due', money(bill.amountDue)),
                              InfoRow('Paid so far', money(bill.amountPaid)),
                              InfoRow('Balance', money(bill.balance),
                                  bold: true),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _amount,
                      label: 'Amount received (NLe)',
                      icon: Icons.payments_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      validator: (v) {
                        final b = _bill;
                        if (b == null) return 'Select a bill first';
                        final n = double.tryParse(v?.trim() ?? '');
                        if (n == null) return 'Enter the amount as a number';
                        if (n <= 0) return 'Amount must be greater than 0';
                        if (n > b.balance + 0.001) {
                          return 'Amount cannot be more than the balance '
                              '(${money(b.balance)})';
                        }
                        return null;
                      },
                    ),
                    if (bill != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => setState(() =>
                              _amount.text = bill.balance.toStringAsFixed(2)),
                          child: const Text('Pay full balance'),
                        ),
                      ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Record payment',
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
