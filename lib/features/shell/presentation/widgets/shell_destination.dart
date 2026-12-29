import 'package:material_ui/material_ui.dart';

/// One bottom-tab destination: label plus unselected/selected icons.
class ShellDestination {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}
