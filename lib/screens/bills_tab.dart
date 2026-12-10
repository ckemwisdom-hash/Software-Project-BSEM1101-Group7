import 'package:flutter/material.dart';

import '../models/bill.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../widgets/bill_tile.dart';
import '../widgets/empty_state.dart';

/// Screen 5 (tab 3): bills with All / Outstanding / Overdue tabs.
class BillsTab extends StatelessWidget {
  const BillsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final all = service.billsByDueDate;
        final outstanding = service.outstandingBills;
        final overdue = service.overdueBills;

        return DefaultTabController(
          length: 3,
          child: Column(
            children: [
              Material(
                color: Colors.white,
                child: TabBar(
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: AppTheme.muted,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                  indicatorColor: AppTheme.gold,
                  indicatorWeight: 3,
                  tabs: [
                    Tab(text: 'All (${all.length})'),
                    Tab(text: 'Unpaid (${outstanding.length})'),
                    Tab(text: 'Overdue (${overdue.length})'),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: TabBarView(
                  children: [
                    _BillList(bills: all, emptyText: 'No bills issued yet.'),
                    _BillList(
                      bills: outstanding,
                      emptyText: 'All bills are fully paid.',
                    ),
                    _BillList(
                      bills: overdue,
                      emptyText: 'No overdue bills.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BillList extends StatelessWidget {
  final List<Bill> bills;
  final String emptyText;

  const _BillList({required this.bills, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    return RefreshIndicator(
      onRefresh: service.refreshData,
      child: bills.isEmpty
          ? ListView(
              children: [
                SizedBox(
                  height: 320,
                  child: EmptyState(
                    icon: Icons.task_alt_rounded,
                    message: emptyText,
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
              itemCount: bills.length,
              itemBuilder: (context, i) => BillTile(
                bill: bills[i],
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.billDetail,
                  arguments: bills[i],
                ),
              ),
            ),
    );
  }
}
