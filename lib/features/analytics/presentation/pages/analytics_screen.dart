import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_color_tokens.dart';
import '../../../../injection.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../cubit/analytics_cubit.dart';
import '../cubit/analytics_state.dart';
import '../widgets/analytics_empty_view.dart';
import '../widgets/analytics_error_view.dart';
import '../widgets/analytics_title.dart';
import '../widgets/loaded_analytics.dart';

/// Analytics screen with month navigation, monthly comparison, and categories.
class AnalyticsScreen extends StatefulWidget {
  /// Optional injected cubit (tests); when null the screen resolves it from DI.
  final AnalyticsCubit? cubit;

  /// Optional clock (tests); defaults to [DateTime.now].
  final DateTime Function()? now;

  const AnalyticsScreen({super.key, this.cubit, this.now});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late final AnalyticsCubit _cubit;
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
      _cubit = getIt<AnalyticsCubit>();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final settings = context.read<SettingsCubit>().state;
    final currencyCode = switch (settings) {
      SettingsReady(:final currencyCode) => currencyCode,
    };
    _cubit.load(currencyCode: currencyCode, month: _currentMonth());
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  DateTime _currentMonth() {
    final now = (widget.now ?? DateTime.now)();
    return DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.colorTokens;
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsReady) {
            _cubit.setCurrency(state.currencyCode);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: tokens.surfaceTile1,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            title: const AnalyticsTitle(),
          ),
          body: BlocBuilder<AnalyticsCubit, AnalyticsState>(
            builder: (context, state) => switch (state) {
              AnalyticsInitial() || AnalyticsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              AnalyticsEmpty() => const AnalyticsEmptyView(),
              AnalyticsLoaded(:final summary) => LoadedAnalytics(
                summary: summary,
                currentMonth: _currentMonth(),
                onMonthSelected: _cubit.selectMonth,
              ),
              AnalyticsError(:final failure) => AnalyticsErrorView(
                failure: failure,
                onRetry: () => _cubit.retry(),
              ),
            },
          ),
        ),
      ),
    );
  }
}
