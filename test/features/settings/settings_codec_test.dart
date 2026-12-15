import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/features/settings/domain/settings_codec.dart';
import 'package:piccraft/features/settings/domain/settings_keys.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';

const _valid = SettingsValues(
  quality: 75,
  exportFormat: ExportFormat.png,
  preserveMetadata: false,
  removeGps: true,
  confirmOverwrite: false,
  haptics: false,
  keepScreenAwake: false,
  languageCode: 'en',
  themeMode: SettingsThemeMode.dark,
);

Map<String, Object?> _raw() => {
  SettingsKeys.themeMode: 'dark',
  SettingsKeys.languageCode: 'en',
  SettingsKeys.defaultQuality: 75,
  SettingsKeys.defaultExportFormat: 'png',
  SettingsKeys.preserveMetadata: false,
  SettingsKeys.removeGps: true,
  SettingsKeys.confirmOverwrite: false,
  SettingsKeys.hapticsEnabled: false,
  SettingsKeys.keepScreenAwake: false,
};

void main() {
  test('empty map decodes to defaults', () {
    expect(SettingsCodec.decode({}), const SettingsValues());
    final decoded = SettingsCodec.decode({});
    expect(decoded.quality, 90);
    expect(decoded.exportFormat, ExportFormat.original);
    expect(decoded.preserveMetadata, isTrue);
    expect(decoded.removeGps, isFalse);
    expect(decoded.confirmOverwrite, isTrue);
    expect(decoded.haptics, isTrue);
    expect(decoded.keepScreenAwake, isTrue);
    expect(decoded.languageCode, 'en');
    expect(decoded.language, AppStrings.english);
    expect(decoded.themeMode, SettingsThemeMode.system);
  });

  test('every valid value round-trips and stores explicit strings', () {
    final encoded = SettingsCodec.encode(_valid);
    expect(encoded[SettingsKeys.themeMode], 'dark');
    expect(encoded[SettingsKeys.defaultExportFormat], 'png');
    expect(encoded.containsKey(SettingsKeys.schemaVersion), isFalse);
    expect(SettingsCodec.decode(encoded), _valid);
    expect(SettingsCodec.decode(encoded).language, AppStrings.english);
  });

  test('theme and format accept only explicit storage values', () {
    for (final entry in {
      SettingsThemeMode.system: 'system',
      SettingsThemeMode.light: 'light',
      SettingsThemeMode.dark: 'dark',
    }.entries) {
      final decoded = SettingsCodec.decode({
        SettingsKeys.themeMode: entry.value,
      });
      expect(decoded.themeMode, entry.key);
    }
    for (final entry in {
      ExportFormat.original: 'original',
      ExportFormat.jpg: 'jpg',
      ExportFormat.png: 'png',
      ExportFormat.webp: 'webp',
    }.entries) {
      final decoded = SettingsCodec.decode({
        SettingsKeys.defaultExportFormat: entry.value,
      });
      expect(decoded.exportFormat, entry.key);
    }
  });

  test('wrong type falls back for that key only and keeps other values', () {
    final cases = <String, List<Object?>>{
      SettingsKeys.themeMode: [true, 1, 'SettingsThemeMode.light'],
      SettingsKeys.languageCode: [1, true, 'fr'],
      SettingsKeys.defaultQuality: ['75', 75.0, true],
      SettingsKeys.defaultExportFormat: [1, true, 'ExportFormat.png'],
      SettingsKeys.preserveMetadata: ['false', 0],
      SettingsKeys.removeGps: ['true', 1],
      SettingsKeys.confirmOverwrite: ['false', 0],
      SettingsKeys.hapticsEnabled: ['false', 1],
      SettingsKeys.keepScreenAwake: ['false', 0],
    };
    for (final entry in cases.entries) {
      for (final bad in entry.value) {
        final raw = _raw()..[entry.key] = bad;
        final decoded = SettingsCodec.decode(raw);
        expect(
          decoded,
          const SettingsValues(
            quality: 75,
            exportFormat: ExportFormat.png,
            preserveMetadata: false,
            removeGps: true,
            confirmOverwrite: false,
            haptics: false,
            keepScreenAwake: false,
            languageCode: 'en',
            themeMode: SettingsThemeMode.dark,
          ).copyWith(
            themeMode: entry.key == SettingsKeys.themeMode
                ? SettingsThemeMode.system
                : SettingsThemeMode.dark,
            languageCode: entry.key == SettingsKeys.languageCode ? 'en' : 'en',
            quality: entry.key == SettingsKeys.defaultQuality ? 90 : 75,
            exportFormat: entry.key == SettingsKeys.defaultExportFormat
                ? ExportFormat.original
                : ExportFormat.png,
            preserveMetadata: entry.key == SettingsKeys.preserveMetadata
                ? true
                : false,
            removeGps: entry.key == SettingsKeys.removeGps ? false : true,
            confirmOverwrite: entry.key == SettingsKeys.confirmOverwrite
                ? true
                : false,
            haptics: entry.key == SettingsKeys.hapticsEnabled ? true : false,
            keepScreenAwake: entry.key == SettingsKeys.keepScreenAwake
                ? true
                : false,
          ),
          reason: '$bad stored under ${entry.key}',
        );
      }
    }
  });

  test('quality clamps to 50..100 and snaps to the nearest step', () {
    const cases = {
      49: 50,
      50: 50,
      52: 50,
      53: 55,
      72: 70,
      73: 75,
      90: 90,
      101: 100,
      999: 100,
      -10: 50,
    };
    for (final entry in cases.entries) {
      final decoded = SettingsCodec.decode({
        SettingsKeys.defaultQuality: entry.key,
      });
      expect(decoded.quality, entry.value, reason: 'quality ${entry.key}');
    }
  });

  test('unknown keys are ignored and not encoded', () {
    final raw = _raw()
      ..['piccraft.settings.future_key'] = 'keep'
      ..['piccraft.settings.legacy_mode'] = 4;
    expect(SettingsCodec.decode(raw), _valid);
    expect(
      SettingsCodec.encode(_valid).containsKey('piccraft.settings.future_key'),
      isFalse,
    );
  });

  test('changedKeys returns only differing keys in stable order', () {
    final oldValues = const SettingsValues();
    final newValues = oldValues.copyWith(
      quality: 70,
      themeMode: SettingsThemeMode.dark,
    );
    final diff = SettingsCodec.changedKeys(oldValues, newValues);
    expect(diff.keys.toList(), [
      SettingsKeys.defaultQuality,
      SettingsKeys.themeMode,
    ]);
    expect(diff[SettingsKeys.defaultQuality], 70);
    expect(diff[SettingsKeys.themeMode], 'dark');
    expect(SettingsCodec.changedKeys(newValues, newValues), isEmpty);
  });
}
