import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Bottom-tab app shell with five destinations; Quick Add opens a route.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _onDestinationSelected(int index) {
    if (index == 2) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const _AddTransactionPlaceholder(),
        ),
      );
      return;
    }
    setState(() => _selectedIndex = index);
  }

  Widget _buildBody() {
    return switch (_selectedIndex) {
      0 => const _DashboardPlaceholder(),
      1 => const _TransactionsPlaceholder(),
      3 => const _AnalyticsPlaceholder(),
      4 => const _SettingsPlaceholder(),
      _ => const _DashboardPlaceholder(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final destinations = <_ShellDestination>[
      _ShellDestination(
        label: l10n.dashboard,
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard,
      ),
      _ShellDestination(
        label: l10n.transactions,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
      ),
      _ShellDestination(
        label: l10n.quickAdd,
        icon: Icons.add_circle_outline,
        selectedIcon: Icons.add_circle,
      ),
      _ShellDestination(
        label: l10n.analytics,
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart,
      ),
      _ShellDestination(
        label: l10n.settings,
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
      ),
    ];

    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: _BottomTabBar(
        destinations: destinations,
        selectedIndex: _selectedIndex,
        onSelected: _onDestinationSelected,
      ),
    );
  }
}

class _ShellDestination {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

class _BottomTabBar extends StatelessWidget {
  final List<_ShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _BottomTabBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _BottomTabItem(
                    key: ValueKey('shell-tab-$i'),
                    destination: destinations[i],
                    selected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomTabItem extends StatelessWidget {
  final _ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _BottomTabItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: destination.label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 22,
                color: color,
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(color: color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderScaffold extends StatelessWidget {
  final String title;

  const _PlaceholderScaffold({required this.title});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          l10n.comingSoon,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _DashboardPlaceholder extends StatelessWidget {
  const _DashboardPlaceholder();

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScaffold(title: AppLocalizations.of(context)!.dashboard);
  }
}

class _TransactionsPlaceholder extends StatelessWidget {
  const _TransactionsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScaffold(
      title: AppLocalizations.of(context)!.transactions,
    );
  }
}

class _AnalyticsPlaceholder extends StatelessWidget {
  const _AnalyticsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScaffold(title: AppLocalizations.of(context)!.analytics);
  }
}

class _SettingsPlaceholder extends StatelessWidget {
  const _SettingsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScaffold(title: AppLocalizations.of(context)!.settings);
  }
}

class _AddTransactionPlaceholder extends StatelessWidget {
  const _AddTransactionPlaceholder();

  @override
  Widget build(BuildContext context) {
    return _PlaceholderScaffold(
      title: AppLocalizations.of(context)!.addTransaction,
    );
  }
}
