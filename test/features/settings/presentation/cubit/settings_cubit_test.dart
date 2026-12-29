import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:masroofy/features/settings/presentation/cubit/settings_state.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('masroofy_settings_');
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(tempDir.path),
    );
  });

  tearDown(() async {
    await HydratedBloc.storage.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  const defaults = SettingsReady(
    themeMode: ThemeMode.system,
    locale: null,
    currencyCode: 'EGP',
  );

  group('SettingsCubit', () {
    test('starts with defaults when nothing is stored', () {
      final cubit = SettingsCubit();
      addTearDown(cubit.close);
      expect(cubit.state, defaults);
    });

    blocTest<SettingsCubit, SettingsState>(
      'setThemeMode emits the chosen theme',
      build: SettingsCubit.new,
      act: (cubit) async {
        cubit.setThemeMode(ThemeMode.dark);
        cubit.setThemeMode(ThemeMode.light);
        cubit.setThemeMode(ThemeMode.system);
      },
      expect: () => const [
        SettingsReady(
          themeMode: ThemeMode.dark,
          currencyCode: 'EGP',
        ),
        SettingsReady(
          themeMode: ThemeMode.light,
          currencyCode: 'EGP',
        ),
        SettingsReady(themeMode: ThemeMode.system, currencyCode: 'EGP'),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setLocale emits en, ar, and null (follow device)',
      build: SettingsCubit.new,
      act: (cubit) async {
        cubit.setLocale(const Locale('ar'));
        cubit.setLocale(const Locale('en'));
        cubit.setLocale(null);
      },
      expect: () => const [
        SettingsReady(
          themeMode: ThemeMode.system,
          locale: Locale('ar'),
          currencyCode: 'EGP',
        ),
        SettingsReady(
          themeMode: ThemeMode.system,
          locale: Locale('en'),
          currencyCode: 'EGP',
        ),
        defaults,
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setLocale ignores unsupported languages',
      build: SettingsCubit.new,
      act: (cubit) => cubit.setLocale(const Locale('fr')),
      expect: () => const <SettingsState>[],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setCurrencyCode emits supported currencies (case-insensitive)',
      build: SettingsCubit.new,
      act: (cubit) async {
        cubit.setCurrencyCode('usd');
        cubit.setCurrencyCode('KWD');
        cubit.setCurrencyCode('SAR');
      },
      expect: () => const [
        SettingsReady(themeMode: ThemeMode.system, currencyCode: 'USD'),
        SettingsReady(themeMode: ThemeMode.system, currencyCode: 'KWD'),
        SettingsReady(themeMode: ThemeMode.system, currencyCode: 'SAR'),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setCurrencyCode ignores unsupported currencies',
      build: SettingsCubit.new,
      act: (cubit) => cubit.setCurrencyCode('XYZ'),
      expect: () => const <SettingsState>[],
    );

    test('JSON round-trips all fields', () {
      final cubit = SettingsCubit();
      addTearDown(cubit.close);
      const state = SettingsReady(
        themeMode: ThemeMode.dark,
        locale: Locale('ar'),
        currencyCode: 'KWD',
      );

      final json = cubit.toJson(state);

      expect(json, {
        'themeMode': 'dark',
        'locale': 'ar',
        'currencyCode': 'KWD',
      });
      expect(cubit.fromJson(json), state);
    });

    test('fromJson falls back per field for missing or corrupt values', () {
      final cubit = SettingsCubit();
      addTearDown(cubit.close);

      expect(cubit.fromJson(const {}), defaults);
      expect(
        cubit.fromJson(const {
          'themeMode': 'neon',
          'locale': 'fr',
          'currencyCode': 'ZZZ',
        }),
        defaults,
      );
      expect(
        cubit.fromJson(const {
          'themeMode': 42,
          'locale': ['ar'],
          'currencyCode': <String, dynamic>{},
        }),
        defaults,
      );
      expect(
        cubit.fromJson(const {'themeMode': 'light'}),
        const SettingsReady(themeMode: ThemeMode.light, currencyCode: 'EGP'),
      );
      expect(
        cubit.fromJson(const {'locale': 'ar', 'currencyCode': 'kwd'}),
        const SettingsReady(
          themeMode: ThemeMode.system,
          locale: Locale('ar'),
          currencyCode: 'KWD',
        ),
      );
    });

    test('persists settings across cubit instances', () async {
      final first = SettingsCubit();
      first.setThemeMode(ThemeMode.dark);
      first.setLocale(const Locale('ar'));
      first.setCurrencyCode('KWD');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await first.close();

      final second = SettingsCubit();
      addTearDown(second.close);

      expect(
        second.state,
        const SettingsReady(
          themeMode: ThemeMode.dark,
          locale: Locale('ar'),
          currencyCode: 'KWD',
        ),
      );
    });

    test('corrupt persisted JSON falls back to defaults', () async {
      await HydratedBloc.storage.write('settings', {
        'themeMode': 'neon',
        'locale': 123,
        'currencyCode': 'ZZZ',
      });

      final cubit = SettingsCubit();
      addTearDown(cubit.close);

      expect(cubit.state, defaults);
    });

    test('non-map persisted payload falls back to defaults', () async {
      await HydratedBloc.storage.write('settings', 'not-a-map');

      final cubit = SettingsCubit();
      addTearDown(cubit.close);

      expect(cubit.state, defaults);
    });
  });
}
