import 'package:flutter/material.dart';

/// Primary action: filled, brand-colored, generous touch target.
///
/// Colors come from the theme ([FilledButtonThemeData]), so the button adapts
/// to light and dark mode automatically. Brand colors are never hardcoded here.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.fullWidth = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.icon(
      onPressed: onPressed,
      icon: icon != null
          ? Padding(padding: const EdgeInsets.only(right: 10), child: icon!)
          : const SizedBox.shrink(),
      label: child,
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        maximumSize: fullWidth ? const Size(double.infinity, 52) : null,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.center,
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Secondary action: outlined, brand-colored outline on a light fill.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.fullWidth = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon != null
          ? Padding(padding: const EdgeInsets.only(right: 10), child: icon!)
          : const SizedBox.shrink(),
      label: child,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        maximumSize: fullWidth ? const Size(double.infinity, 48) : null,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Low-prominence text action for secondary flows.
class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.onPressed, required this.child});

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TextButton(onPressed: onPressed, child: child);
  }
}
