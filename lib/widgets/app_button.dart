import 'package:flutter/material.dart';

/// Full-width button used for the main actions on every screen.
class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool outlined;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = icon == null ? null : Icon(icon, size: 20);
    final text = Text(label);
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? (iconWidget == null
              ? OutlinedButton(onPressed: onPressed, child: text)
              : OutlinedButton.icon(
                  onPressed: onPressed, icon: iconWidget, label: text))
          : (iconWidget == null
              ? FilledButton(onPressed: onPressed, child: text)
              : FilledButton.icon(
                  onPressed: onPressed, icon: iconWidget, label: text)),
    );
  }
}
