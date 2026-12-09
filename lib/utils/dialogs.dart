import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/revenue_service.dart';

/// Shows a Yes/No dialog and returns true when the user confirms.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Asks for confirmation, then logs out and clears the navigation stack.
Future<void> logoutWithConfirm(BuildContext context) async {
  final ok = await confirmDialog(
    context,
    title: 'Log out',
    message: 'Do you want to log out of FCC RevTrack?',
    confirmLabel: 'Log out',
  );
  if (!ok || !context.mounted) return;
  RevenueService.instance.logout();
  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? const Color(0xFFB3261E) : null,
    ));
}
