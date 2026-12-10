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

/// Screen 3 (tab 1): executive dashboard overview, quick actions & recent receipts.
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
        final rate = (service.collectionRate / 100).clamp(0.0, 1.0).toDouble();

        return RefreshIndicator(
          onRefresh: service.refreshData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Executive greeting + live collection progress
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryDark, AppTheme.primary],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppTheme.gold,
                          child: Text(
                            (user?.fullName.isNotEmpty ?? false)
                                ? user!.fullName[0].toUpperCase()
                                : 'F',
                            style: const TextStyle(
                              color: AppTheme.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome, ${user?.fullName ?? 'Staff'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${user?.roleLabel ?? ''} • ${fmtDate(DateTime.now())}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Revenue Collection Rate',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${service.collectionRate.toStringAsFixed(1)}%',
                          style: AppTheme.tabular.copyWith(
                            color: AppTheme.gold,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: rate,
                        minHeight: 8,
                        color: AppTheme.gold,
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                  ],
                ),
              ),

              if (service.overdueCount > 0) ...[
                const SizedBox(height: 12),
                Material(
                  color: AppTheme.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onNavigate(2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppTheme.danger.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: AppTheme.danger),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${service.overdueCount} bill(s) are overdue. Tap to follow up.',
                              style: const TextStyle(
                                color: AppTheme.danger,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppTheme.danger),
                        ],
                      ),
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
                childAspectRatio: 1.38,
                children: [
                  StatCard(
                    icon: Icons.people_outline,
                    label: 'Registered payers',
                    value: '${service.payers.length}',
                    sublabel: 'Active',
                  ),
                  StatCard(
                    icon: Icons.request_quote_outlined,
                    label: 'Total billed',
                    value: money(service.totalBilled),
                    color: AppTheme.neutral,
                    sublabel: '${service.bills.length} bills',
                  ),
                  StatCard(
                    icon: Icons.savings_outlined,
                    label: 'Collected',
                    value: money(service.totalCollected),
                    color: AppTheme.success,
                    sublabel: '${service.payments.length} paid',
                  ),
                  StatCard(
                    icon: Icons.hourglass_bottom_rounded,
                    label: 'Outstanding',
                    value: money(service.totalOutstanding),
                    color: AppTheme.danger,
                    sublabel: '${service.overdueCount} overdue',
                  ),
                ],
              ),

              const SectionHeader('Quick actions'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.35,
                children: [
                  QuickActionCard(
                    icon: Icons.payments_outlined,
                    label: 'Record payment',
                    color: AppTheme.success,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.recordPayment),
                  ),
                  QuickActionCard(
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Register payer',
                    color: AppTheme.primary,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.registerPayer),
                  ),
                  if (service.isAdmin) ...[
                    QuickActionCard(
                      icon: Icons.note_add_outlined,
                      label: 'Issue bill',
                      color: const Color(0xFF1D4ED8),
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.issueBill),
                    ),
                    QuickActionCard(
                      icon: Icons.bar_chart_rounded,
                      label: 'Revenue report',
                      color: AppTheme.warning,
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
                  height: 150,
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: 'No payments recorded yet.',
                  ),
                )
              else
                ...recent.map(
                  (p) => PaymentTile(
                    payment: p,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.receipt,
                        arguments: p),
                  ),
                ),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }
}
