import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constants.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../widgets/selection_dialog.dart';
import '../widgets/settings_list.dart';

/// Preferences screen: theme mode, language, and active currency.
///
/// Reads the shared [SettingsCubit] supplied above the app. Changing the
/// currency only affects new transactions and dashboard totals; existing
/// amounts are never converted or relabeled.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<SettingsCubit>().state as SettingsReady;
    final cubit = context.read<SettingsCubit>();

    final themeLabel = switch (state.themeMode) {
      ThemeMode.system => l10n.themeSystem,
      ThemeMode.light => l10n.themeLight,
      ThemeMode.dark => l10n.themeDark,
    };
    final languageLabel = switch (state.locale?.languageCode) {
      'en' => l10n.languageEnglish,
      'ar' => l10n.languageArabic,
      _ => l10n.followDevice,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: SettingsList(
          themeLabel: themeLabel,
          languageLabel: languageLabel,
          currencyCode: state.currencyCode,
          currencyHelper: l10n.currencyHelper,
          onThemeTap: () => _pickTheme(context, cubit, state.themeMode),
          onLanguageTap: () => _pickLanguage(context, cubit, state.locale),
          onCurrencyTap: () =>
              _pickCurrency(context, cubit, state.currencyCode),
        ),
      ),
    );
  }

  Future<void> _pickTheme(
    BuildContext context,
    SettingsCubit cubit,
    ThemeMode current,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final options = <Option<ThemeMode>>[
      Option(
        key: 'settings-theme-system',
        label: l10n.themeSystem,
        value: ThemeMode.system,
      ),
      Option(
        key: 'settings-theme-light',
        label: l10n.themeLight,
        value: ThemeMode.light,
      ),
      Option(
        key: 'settings-theme-dark',
        label: l10n.themeDark,
        value: ThemeMode.dark,
      ),
    ];
    final selectedValue = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) => SelectionDialog<ThemeMode>(
        title: l10n.theme,
        options: options,
        selected: current,
      ),
    );
    if (selectedValue == null) return;
    cubit.setThemeMode(selectedValue);
  }

  Future<void> _pickLanguage(
    BuildContext context,
    SettingsCubit cubit,
    Locale? current,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final currentIndex = switch (current?.languageCode) {
      'en' => 1,
      'ar' => 2,
      _ => 0,
    };
    final options = <Option<int>>[
      Option(
        key: 'settings-language-device',
        label: l10n.followDevice,
        value: 0,
      ),
      Option(
        key: 'settings-language-en',
        label: l10n.languageEnglish,
        value: 1,
      ),
      Option(key: 'settings-language-ar', label: l10n.languageArabic, value: 2),
    ];
    final selectedIndex = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SelectionDialog<int>(
        title: l10n.language,
        options: options,
        selected: currentIndex,
      ),
    );
    if (selectedIndex == null) return;
    final Locale? locale = switch (selectedIndex) {
      1 => const Locale('en'),
      2 => const Locale('ar'),
      _ => null,
    };
    cubit.setLocale(locale);
  }

  Future<void> _pickCurrency(
    BuildContext context,
    SettingsCubit cubit,
    String current,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final options = <Option<String>>[
      for (final code in AppConstants.supportedCurrencies)
        Option(key: 'settings-currency-$code', label: code, value: code),
    ];
    final selectedValue = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SelectionDialog<String>(
        title: l10n.currency,
        options: options,
        selected: current,
      ),
    );
    if (selectedValue == null) return;
    cubit.setCurrencyCode(selectedValue);
  }
}
