import 'package:flutter/material.dart';

import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/app_button.dart';
import '../widgets/info_row.dart';

/// Screen 14: profile of the signed-in user, app information and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    final user = service.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: AppTheme.primary,
                  child: Icon(Icons.person, size: 48, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(user?.fullName ?? '',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800)),
                Text(user?.roleLabel ?? '',
                    style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ),
          const SizedBox(height: 20),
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
                  InfoRow('Username', user?.username ?? ''),
                  InfoRow('Role', user?.roleLabel ?? ''),
                  const Divider(),
                  InfoRow('Organization', service.councilName),
                  const InfoRow('App', 'FCC RevTrack 1.0.0'),
                  const InfoRow('Module', 'PROG 202 Software Engineering'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Log out',
            icon: Icons.logout,
            outlined: true,
            onPressed: () => logoutWithConfirm(context),
          ),
        ],
      ),
    );
  }
}
