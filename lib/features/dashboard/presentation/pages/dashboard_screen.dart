import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../../../transactions/presentation/pages/add_transaction_screen.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/empty_dashboard.dart';
import '../widgets/error_dashboard.dart';
import '../widgets/loaded_dashboard.dart';

/// Dashboard with active-currency totals, mixed-currency recent transactions,
/// and an entry point to manual transaction entry.
class DashboardScreen extends StatefulWidget {
  /// Optional injected cubit (tests); when null the screen resolves it from DI.
  final DashboardCubit? cubit;

  const DashboardScreen({super.key, this.cubit});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardCubit _cubit;
  late final bool _ownsCubit;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.cubit != null) {
      _ownsCubit = false;
      _cubit = widget.cubit!;
    } else {
      _ownsCubit = true;
      _cubit = getIt<DashboardCubit>();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _cubit.load(currencyCode: _activeCurrencyCode(context));
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  String _activeCurrencyCode(BuildContext context) {
    final settings = context.read<SettingsCubit>().state;
    return switch (settings) {
      SettingsReady(:final currencyCode) => currencyCode,
    };
  }

  void _openAddTransaction() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddTransactionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsReady) {
            _cubit.setCurrencyCode(state.currencyCode);
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.dashboard)),
          body: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, state) => switch (state) {
              DashboardInitial() || DashboardLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              DashboardEmpty() => EmptyDashboard(onAdd: _openAddTransaction),
              DashboardLoaded(:final summary) => LoadedDashboard(
                summary: summary,
                onAdd: _openAddTransaction,
              ),
              DashboardError(:final failure) => ErrorDashboard(
                failure: failure,
                onRetry: () => _cubit.load(),
              ),
            },
          ),
        ),
      ),
    );
  }
}
