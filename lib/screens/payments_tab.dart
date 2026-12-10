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
        final todayTotal =
            service.paymentsToday().fold(0.0, (s, p) => s + p.amount);

        if (payments.isEmpty) {
          return RefreshIndicator(
            onRefresh: service.refreshData,
            child: ListView(
              children: const [
                SizedBox(
                  height: 360,
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message:
                        'No payments recorded yet. Tap "Record payment" to add one.',
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${payments.length} official receipt(s)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.ink,
                        ),
                      ),
                      Text(
                        'Today: ${money(todayTotal)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Total Collected',
                        style: TextStyle(fontSize: 11.5, color: AppTheme.muted),
                      ),
                      Text(
                        money(service.totalCollected),
                        style: AppTheme.tabular.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: RefreshIndicator(
                onRefresh: service.refreshData,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                  itemCount: payments.length,
                  itemBuilder: (context, i) => PaymentTile(
                    payment: payments[i],
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.receipt,
                      arguments: payments[i],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
