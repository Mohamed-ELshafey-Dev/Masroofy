import 'package:material_ui/material_ui.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/constants.dart';
import 'settings_state.dart';

/// App-wide preferences persisted with HydratedBloc.
@injectable
class SettingsCubit extends HydratedCubit<SettingsState> {
  SettingsCubit()
    : super(
        const SettingsReady(
          themeMode: ThemeMode.system,
          locale: null,
          currencyCode: AppConstants.defaultCurrency,
        ),
      );

  static const SettingsReady _defaults = SettingsReady(
    themeMode: ThemeMode.system,
    locale: null,
    currencyCode: AppConstants.defaultCurrency,
  );

  @override
  String get storagePrefix => 'settings';

  void setThemeMode(ThemeMode themeMode) {
    emit((state as SettingsReady).copyWith(themeMode: themeMode));
  }

  /// Pass `null` to follow the device locale again.
  void setLocale(Locale? locale) {
    if (locale != null &&
        !AppConstants.supportedLanguageCodes.contains(locale.languageCode)) {
      return;
    }
    emit(
      (state as SettingsReady).copyWith(
        locale: locale,
        resetLocale: locale == null,
      ),
    );
  }

  void setCurrencyCode(String currencyCode) {
    final code = currencyCode.toUpperCase();
    if (!AppConstants.supportedCurrencies.contains(code)) return;
    emit((state as SettingsReady).copyWith(currencyCode: code));
  }

  @override
  SettingsState fromJson(Map<String, dynamic> json) {
    try {
      final themeMode = switch (json['themeMode']) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => _defaults.themeMode,
      };

      Locale? locale;
      final localeValue = json['locale'];
      if (localeValue is String &&
          AppConstants.supportedLanguageCodes.contains(localeValue)) {
        locale = Locale(localeValue);
      }

      final currencyValue = json['currencyCode'];
      final currencyCode =
          currencyValue is String &&
              AppConstants.supportedCurrencies.contains(
                currencyValue.toUpperCase(),
              )
          ? currencyValue.toUpperCase()
          : _defaults.currencyCode;

      return SettingsReady(
        themeMode: themeMode,
        locale: locale,
        currencyCode: currencyCode,
      );
    } catch (_) {
      return _defaults;
    }
  }

  @override
  Map<String, dynamic> toJson(SettingsState state) {
    return {
      'themeMode': state.themeMode.name,
      'locale': state.locale?.languageCode,
      'currencyCode': state.currencyCode,
    };
  }
}
