import 'package:flutter/material.dart';

import '../models/revenue_type.dart';

import '../models/payment.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class PaymentTile extends StatelessWidget {
  final Payment payment;
  final VoidCallback onTap;

  const PaymentTile({super.key, required this.payment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppTheme.gold.withValues(alpha: 0.2),
          child: const Icon(Icons.receipt_long, color: AppTheme.ink),
        ),
        title: Text(payment.bill.payer.name,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
            '${payment.receiptNo}  ${payment.bill.type.label}\n${fmtDateTime(payment.time)}'),
        isThreeLine: true,
        trailing: Text(
          money(payment.amount),
          style: const TextStyle(
              fontWeight: FontWeight.w800, color: AppTheme.success),
        ),
      ),
    );
  }
}
