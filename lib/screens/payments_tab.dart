import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/payment_tile.dart';

/// Screen 6 (tab 4): payment history, newest first.
class PaymentsTab extends StatelessWidget {
  const PaymentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final payments = service.paymentsNewestFirst;
        if (payments.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            message: 'No payments recorded yet. Tap "Record payment" to add one.',
          );
        }
        return Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${payments.length} receipt(s)',
                      style: TextStyle(color: Colors.grey.shade700)),
                  Text(
                    'Total ${money(service.totalCollected)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.success),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                itemCount: payments.length,
                itemBuilder: (context, i) => PaymentTile(
                  payment: payments[i],
                  onTap: () => Navigator.pushNamed(
                      context, AppRoutes.receipt,
                      arguments: payments[i]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
