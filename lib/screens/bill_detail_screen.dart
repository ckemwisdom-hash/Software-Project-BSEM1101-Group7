import 'package:flutter/material.dart';

import '../models/bill.dart';
import '../models/revenue_type.dart';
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
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: bill.type.accentColor
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(bill.type.icon,
                                    color: bill.type.accentColor, size: 20),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                bill.type.label,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ],
                          ),
                          StatusChip(bill),
                        ],
                      ),
                      const SizedBox(height: 12),
                      InfoRow('Payer', '${bill.payer.name} (${bill.payer.id})'),
                      InfoRow('Description', bill.description),
                      InfoRow('Due date', fmtDate(bill.dueDate)),
                      const Divider(),
                      InfoRow('Amount due', money(bill.amountDue)),
                      InfoRow('Paid so far', money(bill.amountPaid)),
                      InfoRow('Balance', money(bill.balance), bold: true),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: bill.progress,
                          minHeight: 10,
                          color: billStatusColor(bill),
                          backgroundColor: const Color(0xFFEAEFEF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (!bill.isPaid)
                AppButton(
                  label: 'Record a payment',
                  icon: Icons.payments_outlined,
                  onPressed: () => Navigator.pushNamed(
                      context, AppRoutes.recordPayment,
                      arguments: bill),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.success),
                      SizedBox(width: 8),
                      Text(
                        'This bill is fully paid.',
                        style: TextStyle(
                          color: AppTheme.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              SectionHeader('Payments (${bill.payments.length})'),
              if (bill.payments.isEmpty)
                const Text(
                  'No payments recorded against this bill yet.',
                  style: TextStyle(color: AppTheme.muted),
                )
              else
                ...bill.payments.map(
                  (p) => PaymentTile(
                    payment: p,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.receipt,
                        arguments: p),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
