import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/settings/domain/settings_codec.dart';
import 'package:piccraft/features/settings/domain/settings_keys.dart';
import 'package:piccraft/features/settings/domain/settings_migrator.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';

void main() {
  test('version 1 migrator is the identity', () {
    final raw = <String, Object?>{
      SettingsKeys.schemaVersion: 1,
      SettingsKeys.themeMode: 'dark',
      SettingsKeys.defaultQuality: 80,
      'piccraft.settings.future_key': 'keep',
    };
    final result = SettingsMigrator().migrate(1, raw);
    expect(result, raw);
  });

  test('a 1 to 2 step renames a key and changes its type', () {
    var runs = 0;
    final migrator = SettingsMigrator(
      currentVersion: 2,
      steps: {
        1: (raw) {
          runs++;
          final next = Map<String, Object?>.from(raw);
          final legacy = next.remove('piccraft.settings.legacy_quality');
          next[SettingsKeys.defaultQuality] = legacy is String
              ? int.parse(legacy)
              : legacy;
          return next;
        },
      },
    );
    final raw = <String, Object?>{
      SettingsKeys.schemaVersion: 1,
      'piccraft.settings.legacy_quality': '75',
      SettingsKeys.themeMode: 'dark',
      'piccraft.settings.future_key': 'keep',
    };
    final result = migrator.migrate(1, raw);
    expect(runs, 1);
    expect(result[SettingsKeys.schemaVersion], 2);
    expect(result[SettingsKeys.defaultQuality], 75);
    expect(result.containsKey('piccraft.settings.legacy_quality'), isFalse);
    expect(result['piccraft.settings.future_key'], 'keep');
    final decoded = SettingsCodec.decode(result);
    expect(decoded.quality, 75);
    expect(decoded.themeMode, SettingsThemeMode.dark);

    final secondLoad = migrator.migrate(2, result);
    expect(runs, 1);
    expect(secondLoad, result);
  });

  test('steps run once and in version order', () {
    final order = <int>[];
    final migrator = SettingsMigrator(
      currentVersion: 3,
      steps: {
        1: (raw) {
          order.add(1);
          return {...raw, 'step1': 1};
        },
        2: (raw) {
          order.add(2);
          return {...raw, 'step2': 2};
        },
      },
    );
    final result = migrator.migrate(1, {SettingsKeys.schemaVersion: 1});
    expect(order, [1, 2]);
    expect(result['step1'], 1);
    expect(result['step2'], 2);
    expect(result[SettingsKeys.schemaVersion], 3);
  });

  test('a failing step does not crash and affected keys fall back', () {
    final migrator = SettingsMigrator(
      currentVersion: 2,
      steps: {1: (raw) => throw StateError('broken step')},
    );
    final raw = <String, Object?>{
      SettingsKeys.schemaVersion: 1,
      'piccraft.settings.legacy_quality': '75',
      SettingsKeys.themeMode: 'dark',
    };
    late Map<String, Object?> result;
    expect(() => result = migrator.migrate(1, raw), returnsNormally);
    final decoded = SettingsCodec.decode(result);
    expect(decoded.quality, SettingsValues.defaultQuality);
    expect(decoded.themeMode, SettingsThemeMode.dark);
    expect(result[SettingsKeys.schemaVersion], 1);
    expect(result['piccraft.settings.legacy_quality'], '75');
  });

  test('a downgrade keeps unknown keys and the stored version untouched', () {
    final raw = <String, Object?>{
      SettingsKeys.schemaVersion: 99,
      SettingsKeys.themeMode: 'light',
      'piccraft.settings.from_the_future': 'keep',
    };
    final result = SettingsMigrator().migrate(99, raw);
    expect(result, raw);
    expect(result[SettingsKeys.schemaVersion], 99);
    expect(result['piccraft.settings.from_the_future'], 'keep');
    expect(SettingsCodec.decode(result).themeMode, SettingsThemeMode.light);
  });
}
