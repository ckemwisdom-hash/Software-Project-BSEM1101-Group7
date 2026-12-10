import 'package:flutter/material.dart';

import '../models/bill.dart';
import '../models/revenue_type.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'status_chip.dart';

class BillTile extends StatelessWidget {
  final Bill bill;
  final VoidCallback onTap;

  const BillTile({super.key, required this.bill, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = bill.type.accentColor;
    final statusColor = billStatusColor(bill);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(bill.type.icon, color: accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bill.payer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppTheme.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${bill.id} • ${bill.type.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 12.5,
                          ),
                        ),
                        Text(
                          'Due ${fmtDate(bill.dueDate)}',
                          style: TextStyle(
                            color: bill.isOverdue
                                ? AppTheme.danger
                                : AppTheme.muted,
                            fontSize: 11.5,
                            fontWeight: bill.isOverdue
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        money(bill.balance),
                        style: AppTheme.tabular.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppTheme.ink,
                        ),
                      ),
                      const SizedBox(height: 5),
                      StatusChip(bill),
                    ],
                  ),
                ],
              ),
              if (bill.amountPaid > 0 && !bill.isPaid) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: bill.progress,
                    minHeight: 5,
                    color: statusColor,
                    backgroundColor: const Color(0xFFEAEFEF),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
