import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constants.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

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
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
          children: [
            _SettingsRow(
              key: const ValueKey('settings-theme'),
              icon: Icons.brightness_6_outlined,
              title: l10n.theme,
              value: themeLabel,
              onTap: () => _pickTheme(context, cubit, state.themeMode),
            ),
            const SizedBox(height: 12),
            _SettingsRow(
              key: const ValueKey('settings-language'),
              icon: Icons.language_outlined,
              title: l10n.language,
              value: languageLabel,
              onTap: () => _pickLanguage(context, cubit, state.locale),
            ),
            const SizedBox(height: 12),
            _SettingsRow(
              key: const ValueKey('settings-currency'),
              icon: Icons.payments_outlined,
              title: l10n.currency,
              value: state.currencyCode,
              helper: l10n.currencyHelper,
              onTap: () => _pickCurrency(context, cubit, state.currencyCode),
            ),
          ],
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
    final options = <_Option<ThemeMode>>[
      _Option(
        key: 'settings-theme-system',
        label: l10n.themeSystem,
        value: ThemeMode.system,
      ),
      _Option(
        key: 'settings-theme-light',
        label: l10n.themeLight,
        value: ThemeMode.light,
      ),
      _Option(
        key: 'settings-theme-dark',
        label: l10n.themeDark,
        value: ThemeMode.dark,
      ),
    ];
    final selectedValue = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) => _SelectionDialog<ThemeMode>(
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
    final options = <_Option<int>>[
      _Option(
        key: 'settings-language-device',
        label: l10n.followDevice,
        value: 0,
      ),
      _Option(
        key: 'settings-language-en',
        label: l10n.languageEnglish,
        value: 1,
      ),
      _Option(
        key: 'settings-language-ar',
        label: l10n.languageArabic,
        value: 2,
      ),
    ];
    final selectedIndex = await showDialog<int>(
      context: context,
      builder: (dialogContext) => _SelectionDialog<int>(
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
    final options = <_Option<String>>[
      for (final code in AppConstants.supportedCurrencies)
        _Option(
          key: 'settings-currency-$code',
          label: code,
          value: code,
        ),
    ];
    final selectedValue = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _SelectionDialog<String>(
        title: l10n.currency,
        options: options,
        selected: current,
      ),
    );
    if (selectedValue == null) return;
    cubit.setCurrencyCode(selectedValue);
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? helper;
  final VoidCallback onTap;

  const _SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.helper,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            child: Row(
              children: [
                Icon(icon, size: 22, color: scheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        value,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (helper != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          helper!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.expand_more,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Option<T> {
  final String key;
  final String label;
  final T value;

  const _Option({
    required this.key,
    required this.label,
    required this.value,
  });
}

class _SelectionDialog<T> extends StatelessWidget {
  final String title;
  final List<_Option<T>> options;
  final T selected;

  const _SelectionDialog({
    required this.title,
    required this.options,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in options)
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: ValueKey(option.key),
                  onTap: () => Navigator.of(context).pop(option.value),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: option.value == selected
                                    ? scheme.primary
                                    : scheme.onSurface,
                                fontWeight: option.value == selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (option.value == selected) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.check,
                              size: 20,
                              color: scheme.primary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('settings-dialog-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
