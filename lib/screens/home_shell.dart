import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/app_drawer.dart';
import 'bills_tab.dart';
import 'dashboard_tab.dart';
import 'payers_tab.dart';
import 'payments_tab.dart';

/// Main screen after login. Holds the drawer, bottom navigation bar and
/// the four tab pages (Dashboard, Payers, Bills, Payments).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _service = RevenueService.instance;
  int _index = 0;

  static const _titles = ['FCC RevTrack', 'Payers', 'Bills', 'Payments'];

  void _select(int i) => setState(() => _index = i);

  Future<void> _sync() async {
    try {
      await _service.refreshData();
      if (!mounted) return;
      showMessage(context, 'Synced latest records from Supabase.');
    } catch (e) {
      if (!mounted) return;
      showMessage(context, 'Sync failed: $e', error: true);
    }
  }

  Widget? _fab() {
    if (_index == 1) {
      return FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.registerPayer),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('New payer'),
      );
    }
    if (_index == 2 && _service.isAdmin) {
      return FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.issueBill),
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('New bill'),
      );
    }
    if (_index == 3) {
      return FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.recordPayment),
        icon: const Icon(Icons.payments_outlined),
        label: const Text('Record payment'),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final overdueCount = _service.overdueCount;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_titles[_index]),
                if (_index == 0)
                  Text(
                    _service.isSupabaseMode
                        ? 'Supabase Cloud • Live'
                        : 'Demo Mode • Local Data',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            actions: [
              if (_service.isSupabaseMode)
                IconButton(
                  tooltip: 'Sync now',
                  icon: _service.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.sync_rounded),
                  onPressed: _service.isLoading ? null : _sync,
                ),
              IconButton(
                tooltip: 'My profile',
                icon: const Icon(Icons.account_circle_outlined),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.profile),
              ),
            ],
          ),
          drawer: AppDrawer(onSelectTab: _select),
          body: IndexedStack(
            index: _index,
            children: [
              DashboardTab(onNavigate: _select),
              const PayersTab(),
              const BillsTab(),
              const PaymentsTab(),
            ],
          ),
          floatingActionButton: _fab(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people_rounded),
                label: 'Payers',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: overdueCount > 0,
                  label: Text('$overdueCount'),
                  child: const Icon(Icons.description_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: overdueCount > 0,
                  label: Text('$overdueCount'),
                  child: const Icon(Icons.description_rounded),
                ),
                label: 'Bills',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Payments',
              ),
            ],
          ),
        );
      },
    );
  }
}
