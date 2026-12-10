import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import 'supabase_setup_sheet.dart';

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
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.primaryDark, AppTheme.primary],
              ),
            ),
            padding: EdgeInsets.fromLTRB(
                18, MediaQuery.of(context).padding.top + 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Image.asset('assets/images/logo.png',
                          width: 44, height: 44),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? 'Staff Member',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.gold,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              user?.roleLabel ?? '',
                              style: const TextStyle(
                                color: AppTheme.ink,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      service.isSupabaseMode
                          ? Icons.cloud_done_rounded
                          : Icons.offline_bolt_rounded,
                      color: AppTheme.gold,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      service.isSupabaseMode
                          ? 'Supabase Cloud Connected'
                          : 'Local Demo Mode',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard'),
            onTap: () => goTab(0),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Payers'),
            onTap: () => goTab(1),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Bills'),
            onTap: () => goTab(2),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Payments'),
            onTap: () => goTab(3),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_add_alt),
            title: const Text('Register a payer'),
            onTap: () => open(AppRoutes.registerPayer),
          ),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: const Text('Record a payment'),
            onTap: () => open(AppRoutes.recordPayment),
          ),
          if (service.isAdmin) ...[
            ListTile(
              leading: const Icon(Icons.note_add_outlined),
              title: const Text('Issue a bill'),
              onTap: () => open(AppRoutes.issueBill),
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart_rounded),
              title: const Text('Revenue report'),
              onTap: () => open(AppRoutes.reports),
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.cloud_sync_outlined),
            title: const Text('Supabase Settings'),
            subtitle: Text(
              service.isSupabaseMode ? 'Connected' : 'Demo mode',
              style: const TextStyle(fontSize: 12),
            ),
            onTap: () {
              Navigator.pop(context);
              showSupabaseSetupSheet(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('My profile'),
            onTap: () => open(AppRoutes.profile),
          ),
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
