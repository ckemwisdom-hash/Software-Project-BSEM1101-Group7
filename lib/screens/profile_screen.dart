import 'package:flutter/material.dart';

import '../config/supabase_config.dart';
import '../services/revenue_service.dart';
import '../theme/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/app_button.dart';
import '../widgets/info_row.dart';
import '../widgets/supabase_setup_sheet.dart';

/// Screen 14: profile of the signed-in user, backend configuration & logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final user = service.currentUser;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppTheme.primary,
                        child: Text(
                          (user?.fullName.isNotEmpty ?? false)
                              ? user!.fullName[0].toUpperCase()
                              : 'F',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.fullName ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user?.roleLabel ?? '',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      InfoRow('Username', user?.username ?? ''),
                      InfoRow('Email', user?.email ?? ''),
                      InfoRow('Role', user?.roleLabel ?? ''),
                      const Divider(),
                      InfoRow('Organization', service.councilName),
                      InfoRow(
                        'Backend mode',
                        service.isSupabaseMode
                            ? 'Supabase Cloud'
                            : 'Local Demo Mode',
                        bold: true,
                      ),
                      if (service.isSupabaseMode)
                        InfoRow('Project URL', SupabaseConfig.url),
                      const InfoRow('App version', 'FCC RevTrack 1.0.0'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AppButton(
                label: service.isSupabaseMode
                    ? 'Manage Supabase Connection'
                    : 'Connect Supabase Backend',
                icon: Icons.cloud_sync_outlined,
                outlined: true,
                onPressed: () => showSupabaseSetupSheet(context),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Log out',
                icon: Icons.logout_rounded,
                onPressed: () => logoutWithConfirm(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
