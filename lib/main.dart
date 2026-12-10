import 'package:flutter/material.dart';

import 'routes/app_routes.dart';
import 'services/revenue_service.dart';
import 'theme/app_theme.dart';
import 'widgets/mobile_emulator_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RevenueService.instance.initialize();
  runApp(const RevTrackApp());
}

class RevTrackApp extends StatefulWidget {
  const RevTrackApp({super.key});

  @override
  State<RevTrackApp> createState() => _RevTrackAppState();
}

class _RevTrackAppState extends State<RevTrackApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  void _restartApp() {
    _navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(AppRoutes.splash, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'FCC RevTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generate,
      builder: (context, child) => MobileEmulatorShell(
        onRestartApp: _restartApp,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
