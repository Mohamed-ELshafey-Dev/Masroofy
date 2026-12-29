import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import 'settings_row.dart';

/// List of settings rows for theme, language, and currency.
class SettingsList extends StatelessWidget {
  final String themeLabel;
  final String languageLabel;
  final String currencyCode;
  final String currencyHelper;
  final VoidCallback onThemeTap;
  final VoidCallback onLanguageTap;
  final VoidCallback onCurrencyTap;

  const SettingsList({
    super.key,
    required this.themeLabel,
    required this.languageLabel,
    required this.currencyCode,
    required this.currencyHelper,
    required this.onThemeTap,
    required this.onLanguageTap,
    required this.onCurrencyTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
      children: [
        SettingsRow(
          key: const ValueKey('settings-theme'),
          icon: Icons.brightness_6_outlined,
          title: l10n.theme,
          value: themeLabel,
          onTap: onThemeTap,
        ),
        const SizedBox(height: 12),
        SettingsRow(
          key: const ValueKey('settings-language'),
          icon: Icons.language_outlined,
          title: l10n.language,
          value: languageLabel,
          onTap: onLanguageTap,
        ),
        const SizedBox(height: 12),
        SettingsRow(
          key: const ValueKey('settings-currency'),
          icon: Icons.payments_outlined,
          title: l10n.currency,
          value: currencyCode,
          helper: currencyHelper,
          onTap: onCurrencyTap,
        ),
      ],
    );
  }
}
