import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/payment_tile.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

/// Screen 3 (tab 1): overview, quick actions and recent payments.
class DashboardTab extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardTab({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final user = service.currentUser;
        final recent = service.paymentsNewestFirst.take(5).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: AppTheme.gold,
                    child: Icon(Icons.person, color: AppTheme.ink, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${user?.fullName ?? ''}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${user?.roleLabel ?? ''}  ${fmtDate(DateTime.now())}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (service.overdueCount > 0) ...[
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onNavigate(2),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.danger.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppTheme.danger),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${service.overdueCount} bill(s) are overdue. Tap to view them.',
                          style: const TextStyle(
                              color: AppTheme.danger,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppTheme.danger),
                    ],
                  ),
                ),
              ),
            ],
            const SectionHeader('Overview'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                StatCard(
                  icon: Icons.people_outline,
                  label: 'Registered payers',
                  value: '${service.payers.length}',
                ),
                StatCard(
                  icon: Icons.request_quote_outlined,
                  label: 'Total billed',
                  value: money(service.totalBilled),
                  color: AppTheme.neutral,
                ),
                StatCard(
                  icon: Icons.savings_outlined,
                  label: 'Collected',
                  value: money(service.totalCollected),
                  color: AppTheme.success,
                ),
                StatCard(
                  icon: Icons.hourglass_bottom,
                  label: 'Outstanding',
                  value: money(service.totalOutstanding),
                  color: AppTheme.danger,
                ),
              ],
            ),
            const SectionHeader('Quick actions'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.6,
              children: [
                QuickActionCard(
                  icon: Icons.payments_outlined,
                  label: 'Record payment',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.recordPayment),
                ),
                QuickActionCard(
                  icon: Icons.person_add_alt,
                  label: 'Register payer',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.registerPayer),
                ),
                if (service.isAdmin) ...[
                  QuickActionCard(
                    icon: Icons.note_add_outlined,
                    label: 'Issue bill',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.issueBill),
                  ),
                  QuickActionCard(
                    icon: Icons.bar_chart,
                    label: 'Revenue report',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.reports),
                  ),
                ],
              ],
            ),
            SectionHeader(
              'Recent payments',
              trailing: TextButton(
                onPressed: () => onNavigate(3),
                child: const Text('See all'),
              ),
            ),
            if (recent.isEmpty)
              const SizedBox(
                height: 160,
                child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: 'No payments yet.'),
              )
            else
              ...recent.map(
                (p) => PaymentTile(
                  payment: p,
                  onTap: () => Navigator.pushNamed(
                      context, AppRoutes.receipt,
                      arguments: p),
                ),
              ),
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}
