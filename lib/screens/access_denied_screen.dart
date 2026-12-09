import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class AccessDeniedScreen extends StatelessWidget {
  final String message;

  const AccessDeniedScreen({
    super.key,
    this.message = 'Access denied. This page is for the Revenue Manager only.',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Not available')),
      body: EmptyState(icon: Icons.lock_outline, message: message),
    );
  }
}
