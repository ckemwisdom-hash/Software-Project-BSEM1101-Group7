import 'package:flutter/material.dart';

import '../models/payer.dart';
import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_button.dart';
import '../widgets/bill_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/info_row.dart';
import '../widgets/section_header.dart';

/// Screen 7: details of one payer and all of their bills.
/// Receives the [Payer] through route arguments.
class PayerDetailScreen extends StatelessWidget {
  final Payer payer;

  const PayerDetailScreen({super.key, required this.payer});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    return Scaffold(
      appBar: AppBar(title: Text(payer.name)),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final bills = service.billsOf(payer);
          final balance = service.balanceOf(payer);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        child: Text(payer.initial,
                            style: const TextStyle(fontSize: 26)),
                      ),
                      const SizedBox(height: 12),
                      InfoRow('Payer ID', payer.id),
                      InfoRow('Phone', payer.phone),
                      InfoRow('Ward', '${payer.ward}'),
                      const Divider(),
                      InfoRow('Balance owed', money(balance), bold: true),
                    ],
                  ),
                ),
              ),
              if (service.isAdmin) ...[
                const SizedBox(height: 12),
                AppButton(
                  label: 'Issue a bill to ${payer.name.split(' ').first}',
                  icon: Icons.note_add_outlined,
                  outlined: true,
                  onPressed: () => Navigator.pushNamed(
                      context, AppRoutes.issueBill,
                      arguments: payer),
                ),
              ],
              SectionHeader('Bills (${bills.length})'),
              if (bills.isEmpty)
                const SizedBox(
                  height: 160,
                  child: EmptyState(
                      icon: Icons.description_outlined,
                      message: 'This payer has no bills yet.'),
                )
              else
                ...bills.map((b) => BillTile(
                      bill: b,
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.billDetail,
                          arguments: b),
                    )),
            ],
          );
        },
      ),
    );
  }
}
