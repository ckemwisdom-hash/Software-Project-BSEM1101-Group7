import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/payer_tile.dart';

/// Screen 4 (tab 2): searchable list of payers.
class PayersTab extends StatefulWidget {
  const PayersTab({super.key});

  @override
  State<PayersTab> createState() => _PayersTabState();
}

class _PayersTabState extends State<PayersTab> {
  final _service = RevenueService.instance;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final results = _service.searchPayers(_search.text);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search by name, phone or ward number',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(_search.clear),
                        ),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.person_search,
                      message: 'No payer found for "${_search.text}".')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final payer = results[i];
                        return PayerTile(
                          payer: payer,
                          balance: _service.balanceOf(payer),
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.payerDetail,
                              arguments: payer),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
