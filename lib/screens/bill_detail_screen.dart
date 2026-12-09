import 'package:flutter/material.dart';

import '../models/revenue_type.dart';

import '../models/bill.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_button.dart';
import '../widgets/info_row.dart';
import '../widgets/payment_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/status_chip.dart';

/// Screen 9: one bill, its progress and the payments made against it.
/// Receives the [Bill] through route arguments.
class BillDetailScreen extends StatelessWidget {
  final Bill bill;

  const BillDetailScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bill ${bill.id}')),
      body: ListenableBuilder(
        listenable: RevenueService.instance,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(bill.type.label,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          StatusChip(bill),
                        ],
                      ),
                      const SizedBox(height: 8),
                      InfoRow('Payer', '${bill.payer.name} (${bill.payer.id})'),
                      InfoRow('Description', bill.description),
                      InfoRow('Due date', fmtDate(bill.dueDate)),
                      const Divider(),
                      InfoRow('Amount due', money(bill.amountDue)),
                      InfoRow('Paid so far', money(bill.amountPaid)),
                      InfoRow('Balance', money(bill.balance), bold: true),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: bill.progress,
                          minHeight: 10,
                          color: billStatusColor(bill),
                          backgroundColor: Colors.grey.shade200,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!bill.isPaid)
                AppButton(
                  label: 'Record a payment',
                  icon: Icons.payments_outlined,
                  onPressed: () => Navigator.pushNamed(
                      context, AppRoutes.recordPayment,
                      arguments: bill),
                )
              else
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.success),
                    SizedBox(width: 8),
                    Text('This bill is fully paid.',
                        style: TextStyle(color: AppTheme.success)),
                  ],
                ),
              SectionHeader('Payments (${bill.payments.length})'),
              if (bill.payments.isEmpty)
                Text('No payments yet.',
                    style: TextStyle(color: Colors.grey.shade700))
              else
                ...bill.payments.map((p) => PaymentTile(
                      payment: p,
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.receipt,
                          arguments: p),
                    )),
            ],
          );
        },
      ),
    );
  }
}
