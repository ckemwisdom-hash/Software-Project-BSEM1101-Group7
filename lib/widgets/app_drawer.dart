import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';

/// Navigation drawer shown on the home shell.
class AppDrawer extends StatelessWidget {
  final ValueChanged<int> onSelectTab;

  const AppDrawer({super.key, required this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    final user = service.currentUser;

    void goTab(int i) {
      Navigator.pop(context);
      onSelectTab(i);
    }

    void open(String route) {
      Navigator.pop(context);
      Navigator.pushNamed(context, route);
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: AppTheme.primary,
            padding: EdgeInsets.fromLTRB(
                16, MediaQuery.of(context).padding.top + 16, 16, 16),
            child: Row(
              children: [
                Image.asset('assets/images/logo.png', width: 56, height: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        user?.roleLabel ?? '',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              onTap: () => goTab(0)),
          ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Payers'),
              onTap: () => goTab(1)),
          ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Bills'),
              onTap: () => goTab(2)),
          ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Payments'),
              onTap: () => goTab(3)),
          const Divider(),
          ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: const Text('Register a payer'),
              onTap: () => open(AppRoutes.registerPayer)),
          ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Record a payment'),
              onTap: () => open(AppRoutes.recordPayment)),
          if (service.isAdmin) ...[
            ListTile(
                leading: const Icon(Icons.note_add_outlined),
                title: const Text('Issue a bill'),
                onTap: () => open(AppRoutes.issueBill)),
            ListTile(
                leading: const Icon(Icons.bar_chart),
                title: const Text('Revenue report'),
                onTap: () => open(AppRoutes.reports)),
          ],
          const Divider(),
          ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: const Text('My profile'),
              onTap: () => open(AppRoutes.profile)),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.danger),
            title: const Text('Log out',
                style: TextStyle(color: AppTheme.danger)),
            onTap: () {
              Navigator.pop(context);
              logoutWithConfirm(context);
            },
          ),
        ],
      ),
    );
  }
}
