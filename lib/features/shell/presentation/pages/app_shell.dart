import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../analytics/presentation/pages/analytics_screen.dart';
import '../../../dashboard/presentation/pages/dashboard_screen.dart';
import '../../../settings/presentation/pages/settings_screen.dart';
import '../../../transactions/presentation/pages/add_transaction_screen.dart';
import '../../../transactions/presentation/pages/transactions_screen.dart';
import '../widgets/bottom_tab_bar.dart';
import '../widgets/shell_destination.dart';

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
        MaterialPageRoute<void>(builder: (_) => const AddTransactionScreen()),
      );
      return;
    }
    setState(() => _selectedIndex = index);
  }

  Widget _buildBody() {
    return switch (_selectedIndex) {
      0 => const DashboardScreen(),
      1 => const TransactionsScreen(),
      3 => const AnalyticsScreen(),
      4 => const SettingsScreen(),
      _ => const DashboardScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final destinations = <ShellDestination>[
      ShellDestination(
        label: l10n.dashboard,
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard,
      ),
      ShellDestination(
        label: l10n.transactions,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
      ),
      ShellDestination(
        label: l10n.quickAdd,
        icon: Icons.add_circle_outline,
        selectedIcon: Icons.add_circle,
      ),
      ShellDestination(
        label: l10n.analytics,
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart,
      ),
      ShellDestination(
        label: l10n.settings,
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
      ),
    ];

    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: BottomTabBar(
        destinations: destinations,
        selectedIndex: _selectedIndex,
        onSelected: _onDestinationSelected,
      ),
    );
  }
}
