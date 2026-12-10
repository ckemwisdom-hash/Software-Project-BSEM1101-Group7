import 'package:flutter/material.dart';

import '../models/bill.dart';
import '../theme/app_theme.dart';

Color billStatusColor(Bill bill) {
  if (bill.isPaid) return AppTheme.success;
  if (bill.isOverdue) return AppTheme.danger;
  if (bill.amountPaid > 0) return AppTheme.warning;
  return AppTheme.neutral;
}

class StatusChip extends StatelessWidget {
  final Bill bill;

  const StatusChip(this.bill, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = billStatusColor(bill);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        bill.status,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
