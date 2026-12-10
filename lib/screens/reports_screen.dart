import 'package:flutter/material.dart';

import '../models/revenue_type.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/payment_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

/// Screen 13: revenue analytics report (Revenue Manager only).
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Revenue report')),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final today = service.paymentsToday();
          final todayTotal = today.fold(0.0, (s, p) => s + p.amount);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Report date: ${fmtDate(DateTime.now())}',
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    service.isSupabaseMode ? 'Supabase Live' : 'Demo Data',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.38,
                children: [
                  StatCard(
                    icon: Icons.request_quote_outlined,
                    label: 'Total billed',
                    value: money(service.totalBilled),
                    color: AppTheme.neutral,
                  ),
                  StatCard(
                    icon: Icons.savings_outlined,
                    label: 'Total collected',
                    value: money(service.totalCollected),
                    color: AppTheme.success,
                  ),
                  StatCard(
                    icon: Icons.hourglass_bottom_rounded,
                    label: 'Outstanding',
                    value: money(service.totalOutstanding),
                    color: AppTheme.danger,
                  ),
                  StatCard(
                    icon: Icons.percent_rounded,
                    label: 'Collection rate',
                    value: '${service.collectionRate.toStringAsFixed(1)}%',
                  ),
                ],
              ),
              const SectionHeader('Performance by revenue type'),
              ...RevenueType.values.map((type) {
                final billed = service.billedFor(type);
                final collected = service.collectedFor(type);
                final rate = billed == 0 ? 0.0 : collected / billed;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: type.accentColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(type.icon,
                                  color: type.accentColor, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                type.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15.5,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ),
                            Text(
                              '${(rate * 100).toStringAsFixed(1)}%',
                              style: AppTheme.tabular.copyWith(
                                fontWeight: FontWeight.w800,
                                color: type.accentColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: rate.clamp(0.0, 1.0).toDouble(),
                            minHeight: 8,
                            color: type.accentColor,
                            backgroundColor: const Color(0xFFEAEFEF),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Billed: ${money(billed)}',
                              style: const TextStyle(
                                  color: AppTheme.muted, fontSize: 12.5),
                            ),
                            Text(
                              'Collected: ${money(collected)}',
                              style: const TextStyle(
                                color: AppTheme.success,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              SectionHeader(
                'Collections today',
                trailing: Text(
                  money(todayTotal),
                  style: AppTheme.tabular.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.success,
                  ),
                ),
              ),
              if (today.isEmpty)
                const Text(
                  'No payments recorded today.',
                  style: TextStyle(color: AppTheme.muted),
                )
              else
                ...today.map((p) => PaymentTile(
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
