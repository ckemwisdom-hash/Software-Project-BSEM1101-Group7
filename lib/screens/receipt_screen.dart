import 'package:flutter/material.dart';

import '../models/revenue_type.dart';

import '../models/payment.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_button.dart';
import '../widgets/info_row.dart';
import '../widgets/status_chip.dart';

/// Screen 12: official receipt for one payment.
/// Receives the [Payment] through route arguments.
class ReceiptScreen extends StatelessWidget {
  final Payment payment;

  const ReceiptScreen({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    final bill = payment.bill;
    final council = RevenueService.instance.councilName.toUpperCase();

    return Scaffold(
      appBar: AppBar(title: Text('Receipt ${payment.receiptNo}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Image.asset('assets/images/logo.png', width: 70, height: 70),
                  const SizedBox(height: 8),
                  Text(council,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                  const Text('Official Revenue Receipt'),
                  const Divider(height: 28),
                  InfoRow('Receipt no.', payment.receiptNo, bold: true),
                  InfoRow('Date and time', fmtDateTime(payment.time)),
                  InfoRow('Collected by', payment.collector),
                  InfoRow('Payer', '${bill.payer.name} (${bill.payer.id})'),
                  InfoRow('Bill', '${bill.id}  ${bill.type.label}'),
                  InfoRow('Description', bill.description),
                  const Divider(height: 28),
                  InfoRow('Amount paid', money(payment.amount), bold: true),
                  InfoRow('Bill total', money(bill.amountDue)),
                  InfoRow('Balance', money(bill.balance)),
                  const SizedBox(height: 8),
                  StatusChip(bill),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'View this bill',
            icon: Icons.description_outlined,
            outlined: true,
            onPressed: () => Navigator.pushNamed(
                context, AppRoutes.billDetail,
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
