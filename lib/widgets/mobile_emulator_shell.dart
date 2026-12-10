import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/revenue_service.dart';
import '../theme/app_theme.dart';

class EmulatorDevice {
  final String name;
  final String osLabel;
  final double width;
  final double height;
  final bool dynamicIsland;

  const EmulatorDevice({
    required this.name,
    required this.osLabel,
    required this.width,
    required this.height,
    this.dynamicIsland = false,
  });
}

const List<EmulatorDevice> kEmulatorDevices = [
  EmulatorDevice(
    name: 'Pixel 9',
    osLabel: 'Android 15',
    width: 390,
    height: 844,
  ),
  EmulatorDevice(
    name: 'Galaxy S24',
    osLabel: 'Android 15',
    width: 360,
    height: 780,
  ),
  EmulatorDevice(
    name: 'iPhone 16',
    osLabel: 'iOS 18',
    width: 393,
    height: 852,
    dynamicIsland: true,
  ),
  EmulatorDevice(
    name: 'Compact',
    osLabel: 'Android Go',
    width: 340,
    height: 700,
  ),
];

/// Wraps the app inside an interactive smartphone emulator frame when running
/// on desktop or wide web browsers. On real mobile devices it passes [child]
/// straight through full-screen.
class MobileEmulatorShell extends StatefulWidget {
  final Widget child;
  final VoidCallback onRestartApp;

  const MobileEmulatorShell({
    super.key,
    required this.child,
    required this.onRestartApp,
  });

  @override
  State<MobileEmulatorShell> createState() => _MobileEmulatorShellState();
}

class _MobileEmulatorShellState extends State<MobileEmulatorShell> {
  int _deviceIndex = 0;
  bool _emulatorEnabled = true;
  bool _showSidebar = true;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  bool get _isDesktopOrWebHost {
    if (kIsWeb) return true;
    return switch (defaultTargetPlatform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows =>
        true,
      _ => false,
    };
  }

  String get _clockString {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (!_isDesktopOrWebHost || !_emulatorEnabled || media.size.width < 520) {
      if (!_isDesktopOrWebHost) return widget.child;
      return Stack(
        children: [
          widget.child,
          if (media.size.width >= 520)
            Positioned(
              right: 14,
              bottom: 14,
              child: Material(
                color: AppTheme.ink.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(30),
                elevation: 6,
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => setState(() => _emulatorEnabled = true),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_android, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Phone Emulator',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    final device = kEmulatorDevices[_deviceIndex];
    final showPanel = _showSidebar && media.size.width >= 820;

    return Material(
      color: const Color(0xFF0D1714),
      child: Row(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Subtle studio background glow
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: [
                          AppTheme.primary.withValues(alpha: 0.25),
                          const Color(0xFF0A120F),
                        ],
                      ),
                    ),
                  ),
                ),
                // Phone frame centered and auto-fitted to the window
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: _PhoneFrame(
                        device: device,
                        clockString: _clockString,
                        child: MediaQuery(
                          data: media.copyWith(
                            size: Size(device.width, device.height),
                            padding: const EdgeInsets.only(top: 34, bottom: 18),
                            viewPadding:
                                const EdgeInsets.only(top: 34, bottom: 18),
                            viewInsets: EdgeInsets.zero,
                          ),
                          child: SizedBox(
                            width: device.width,
                            height: device.height,
                            child: widget.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (media.size.width >= 820)
                  Positioned(
                    top: 14,
                    right: 14,
                    child: _StudioChipButton(
                      icon: _showSidebar
                          ? Icons.chevron_right
                          : Icons.tune_rounded,
                      label: _showSidebar ? 'Hide Controls' : 'Emulator Controls',
                      onTap: () =>
                          setState(() => _showSidebar = !_showSidebar),
                    ),
                  ),
              ],
            ),
          ),
          if (showPanel)
            _EmulatorControlPanel(
              devices: kEmulatorDevices,
              selectedIndex: _deviceIndex,
              onSelectDevice: (i) => setState(() => _deviceIndex = i),
              onRestartApp: widget.onRestartApp,
              onExpandFullscreen: () =>
                  setState(() => _emulatorEnabled = false),
            ),
        ],
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  final EmulatorDevice device;
  final String clockString;
  final Widget child;

  const _PhoneFrame({
    required this.device,
    required this.clockString,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    const double bezel = 13;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Left hardware volume rocker
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 4,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF394641),
                borderRadius:
                    BorderRadius.horizontal(left: Radius.circular(3)),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: 4,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF394641),
                borderRadius:
                    BorderRadius.horizontal(left: Radius.circular(3)),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(bezel),
          decoration: BoxDecoration(
            color: const Color(0xFF1A221F),
            borderRadius: BorderRadius.circular(44),
            border: Border.all(color: const Color(0xFF3A4943), width: 2.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 42,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: SizedBox(
              width: device.width,
              height: device.height,
              child: Stack(
                children: [
                  child,
                  // Top realistic mobile status bar overlay
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 34,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.24),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              clockString,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            if (device.dynamicIsland)
                              Container(
                                width: 88,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              )
                            else
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF2E3834),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.signal_cellular_4_bar,
                                    color: Colors.white, size: 13),
                                SizedBox(width: 4),
                                Icon(Icons.wifi, color: Colors.white, size: 13),
                                SizedBox(width: 4),
                                Icon(Icons.battery_5_bar,
                                    color: Colors.white, size: 14),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom gesture navigation bar
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 6,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 112,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Right hardware power button
        Container(
          width: 4,
          height: 64,
          margin: const EdgeInsets.only(bottom: 120),
          decoration: const BoxDecoration(
            color: Color(0xFF394641),
            borderRadius: BorderRadius.horizontal(right: Radius.circular(3)),
          ),
        ),
      ],
    );
  }
}

class _EmulatorControlPanel extends StatelessWidget {
  final List<EmulatorDevice> devices;
  final int selectedIndex;
  final ValueChanged<int> onSelectDevice;
  final VoidCallback onRestartApp;
  final VoidCallback onExpandFullscreen;

  const _EmulatorControlPanel({
    required this.devices,
    required this.selectedIndex,
    required this.onSelectDevice,
    required this.onRestartApp,
    required this.onExpandFullscreen,
  });

  @override
  Widget build(BuildContext context) {
    final service = RevenueService.instance;
    final current = devices[selectedIndex];

    return Container(
      width: 280,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF13201C),
        border: Border(left: BorderSide(color: Color(0xFF243831))),
      ),
      padding: const EdgeInsets.all(20),
      child: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final isCloud = service.isSupabaseMode;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.phone_android_rounded,
                        color: AppTheme.gold, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mobile Emulator',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'FCC RevTrack Runner',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isCloud
                      ? AppTheme.success.withValues(alpha: 0.18)
                      : AppTheme.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCloud
                        ? AppTheme.success.withValues(alpha: 0.5)
                        : AppTheme.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isCloud ? Icons.cloud_done_rounded : Icons.storage_rounded,
                      color: isCloud ? const Color(0xFF4ADE80) : AppTheme.gold,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isCloud ? 'Supabase Cloud Live' : 'Local Demo Mode',
                        style: TextStyle(
                          color:
                              isCloud ? const Color(0xFF86EFAC) : AppTheme.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'DEVICE PRESET',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(devices.length, (i) {
                  final d = devices[i];
                  final selected = i == selectedIndex;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelectDevice(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppTheme.primary
                            : const Color(0xFF1C2D28),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? AppTheme.gold
                              : const Color(0xFF2A4038),
                        ),
                      ),
                      child: Text(
                        d.name,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Text(
                '${current.osLabel} • ${current.width.toInt()} × ${current.height.toInt()} dp',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 22),
              const Text(
                'ACTIONS',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              _PanelActionButton(
                icon: Icons.restart_alt_rounded,
                label: 'Restart App (Splash)',
                onTap: onRestartApp,
              ),
              const SizedBox(height: 8),
              _PanelActionButton(
                icon: Icons.open_in_full_rounded,
                label: 'Expand Full Window',
                onTap: onExpandFullscreen,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2924),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF283D36)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo Credentials',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Manager: admin / admin123\nCollector: officer / officer123',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PanelActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PanelActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B2B26),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.gold, size: 18),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudioChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _StudioChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B2B26),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
