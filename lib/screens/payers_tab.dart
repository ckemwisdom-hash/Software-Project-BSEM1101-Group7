import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/payer_tile.dart';

/// Screen 4 (tab 2): searchable & ward-filterable list of payers.
class PayersTab extends StatefulWidget {
  const PayersTab({super.key});

  @override
  State<PayersTab> createState() => _PayersTabState();
}

class _PayersTabState extends State<PayersTab> {
  final _service = RevenueService.instance;
  final _search = TextEditingController();
  int? _wardFilter;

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
        final wards = _service.availableWards;
        final results = _service.searchPayers(
          _search.text,
          wardFilter: _wardFilter,
        );

        return Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                children: [
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search name, ID, phone or business...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => setState(_search.clear),
                            ),
                    ),
                  ),
                  if (wards.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 34,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('All wards'),
                              selected: _wardFilter == null,
                              onSelected: (_) =>
                                  setState(() => _wardFilter = null),
                            ),
                          ),
                          ...wards.map(
                            (w) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text('Ward $w'),
                                selected: _wardFilter == w,
                                onSelected: (_) => setState(() =>
                                    _wardFilter = _wardFilter == w ? null : w),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _service.refreshData,
                child: results.isEmpty
                    ? ListView(
                        children: [
                          SizedBox(
                            height: 320,
                            child: EmptyState(
                              icon: Icons.person_search,
                              message:
                                  'No payer found for "${_search.text}".',
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                        itemCount: results.length,
                        itemBuilder: (context, i) {
                          final payer = results[i];
                          return PayerTile(
                            payer: payer,
                            balance: _service.balanceOf(payer),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.payerDetail,
                              arguments: payer,
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
