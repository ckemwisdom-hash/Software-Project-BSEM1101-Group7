import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/payment.dart';
import '../models/revenue_type.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/formatters.dart';
import '../widgets/app_button.dart';
import '../widgets/info_row.dart';
import '../widgets/status_chip.dart';

/// Screen 12: official council receipt for one payment.
class ReceiptScreen extends StatelessWidget {
  final Payment payment;

  const ReceiptScreen({super.key, required this.payment});

  Future<void> _copySummary(BuildContext context) async {
    final bill = payment.bill;
    final text = 'FREETOWN CITY COUNCIL - OFFICIAL RECEIPT\n'
        'Receipt: ${payment.receiptNo}\n'
        'Date: ${fmtDateTime(payment.time)}\n'
        'Payer: ${bill.payer.name} (${bill.payer.id})\n'
        'Bill: ${bill.id} (${bill.type.label})\n'
        'Method: ${payment.paymentMethod}\n'
        'Amount Paid: ${money(payment.amount)}\n'
        'Remaining Balance: ${money(bill.balance)}\n'
        'Collector: ${payment.collector}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    showMessage(context, 'Receipt copied to clipboard.');
  }

  @override
  Widget build(BuildContext context) {
    final bill = payment.bill;
    final council = RevenueService.instance.councilName.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('Receipt ${payment.receiptNo}'),
        actions: [
          IconButton(
            tooltip: 'Copy receipt',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () => _copySummary(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primary, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(18)),
                  ),
                  child: Column(
                    children: [
                      Image.asset('assets/images/logo.png',
                          width: 58, height: 58),
                      const SizedBox(height: 8),
                      Text(
                        council,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppTheme.ink,
                        ),
                      ),
                      const Text(
                        'Official Revenue Payment Receipt',
                        style: TextStyle(color: AppTheme.muted, fontSize: 12.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        money(payment.amount),
                        style: AppTheme.tabular.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'VERIFIED PAYMENT',
                          style: TextStyle(
                            color: AppTheme.success,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      InfoRow('Receipt no.', payment.receiptNo, bold: true),
                      InfoRow('Date & time', fmtDateTime(payment.time)),
                      InfoRow('Method', payment.paymentMethod),
                      InfoRow('Collected by', payment.collector),
                      if (payment.notes != null && payment.notes!.isNotEmpty)
                        InfoRow('Notes', payment.notes!),
                      const Divider(),
                      InfoRow(
                          'Payer', '${bill.payer.name} (${bill.payer.id})'),
                      InfoRow('Bill', '${bill.id} • ${bill.type.label}'),
                      InfoRow('Description', bill.description),
                      const Divider(),
                      InfoRow('Bill total', money(bill.amountDue)),
                      InfoRow('Amount paid', money(payment.amount), bold: true),
                      InfoRow('Balance', money(bill.balance), bold: true),
                      const SizedBox(height: 10),
                      StatusChip(bill),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'View this bill',
            icon: Icons.description_outlined,
            outlined: true,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.billDetail,
                arguments: bill),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Back to home',
            icon: Icons.home_outlined,
            onPressed: () => Navigator.popUntil(
                context, ModalRoute.withName(AppRoutes.home)),
          ),
        ],
      ),
    );
  }
}
