import 'package:flutter/material.dart';

import '../models/payer.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class PayerTile extends StatelessWidget {
  final Payer payer;
  final double balance;
  final VoidCallback onTap;

  const PayerTile({
    super.key,
    required this.payer,
    required this.balance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          child: Text(payer.initial),
        ),
        title: Text(payer.name,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${payer.id}  Ward ${payer.ward}\n${payer.phone}'),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              money(balance),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: balance > 0 ? AppTheme.danger : AppTheme.success,
              ),
            ),
            Text('owed', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
