import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/settings/data/non_persistent_settings_repository.dart';
import 'package:piccraft/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:piccraft/features/settings/domain/settings_keys.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _values = SettingsValues(
  quality: 70,
  exportFormat: ExportFormat.png,
  preserveMetadata: false,
  removeGps: true,
  confirmOverwrite: false,
  haptics: false,
  keepScreenAwake: false,
  languageCode: 'en',
  themeMode: SettingsThemeMode.dark,
);

class _CountingStore implements SettingsStore {
  _CountingStore(this.inner);

  final SettingsStore inner;
  final List<Map<String, Object?>> writes = [];

  @override
  Future<Map<String, Object?>> readAll() => inner.readAll();

  @override
  Future<void> write(Map<String, Object?> values) {
    writes.add(Map<String, Object?>.of(values));
    return inner.write(values);
  }
}

class _FlakyStore implements SettingsStore {
  _FlakyStore();

  bool fail = true;
  final Map<String, Object?> stored = {};

  @override
  Future<Map<String, Object?>> readAll() async => Map.of(stored);

  @override
  Future<void> write(Map<String, Object?> values) async {
    if (fail) {
      throw StateError('disk full');
    }
    stored.addAll(values);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('save then a new repository loads the same values', () async {
    final repo = await SharedPrefsSettingsRepository.open();
    await repo.save(_values);
    await repo.flush();

    final reopened = await SharedPrefsSettingsRepository.open();
    expect(reopened.load(), _values);
    final raw = await SharedPreferencesAsync().getAll();
    expect(raw[SettingsKeys.schemaVersion], 1);
    expect(raw[SettingsKeys.themeMode], 'dark');
    expect(raw[SettingsKeys.defaultExportFormat], 'png');
    expect(raw[SettingsKeys.defaultQuality], 70);
    expect(raw[SettingsKeys.hapticsEnabled], false);
  });

  test('first write writes schema_version and defaults stay out', () async {
    final prefs = SharedPreferencesAsync();
    final store = _CountingStore(SharedPreferencesSettingsStore(prefs));
    final repo = await SharedPrefsSettingsRepository.open(store: store);
    await repo.save(
      repo.load().copyWith(quality: 70, themeMode: SettingsThemeMode.dark),
    );
    await repo.flush();
    expect(store.writes, hasLength(1));
    expect(store.writes.single.keys.toList(), [
      SettingsKeys.defaultQuality,
      SettingsKeys.schemaVersion,
      SettingsKeys.themeMode,
    ]);
    final raw = await prefs.getAll();
    expect(raw[SettingsKeys.schemaVersion], 1);
    expect(raw.containsKey(SettingsKeys.defaultExportFormat), isFalse);
  });

  test('second save with no change performs zero store writes', () async {
    final store = _CountingStore(
      SharedPreferencesSettingsStore(SharedPreferencesAsync()),
    );
    final repo = await SharedPrefsSettingsRepository.open(store: store);
    final changed = repo.load().copyWith(quality: 70);
    await repo.save(changed);
    await repo.flush();
    expect(store.writes, hasLength(1));
    await repo.save(changed);
    await repo.flush();
    expect(store.writes, hasLength(1));
    await repo.save(repo.load());
    await repo.flush();
    expect(store.writes, hasLength(1));
  });

  test('flush completes after pending writes', () async {
    final repo = await SharedPrefsSettingsRepository.open();
    final saves = <Future<void>>[];
    for (var q = 50; q <= 100; q += 5) {
      saves.add(repo.save(repo.load().copyWith(quality: q)));
    }
    await repo.flush();
    await Future.wait(saves);
    final reopened = await SharedPrefsSettingsRepository.open();
    expect(reopened.load().quality, 100);
  });

  test('a throwing store never throws out of save or flush', () async {
    final store = _FlakyStore();
    final repo = await SharedPrefsSettingsRepository.open(store: store);
    await expectLater(repo.save(repo.load().copyWith(quality: 75)), completes);
    await expectLater(repo.flush(), completes);
    expect(store.stored, isEmpty);

    store.fail = false;
    await repo.save(repo.load().copyWith(quality: 65));
    await repo.flush();
    expect(store.stored[SettingsKeys.defaultQuality], 65);
    expect(store.stored[SettingsKeys.schemaVersion], 1);
  });

  test('unknown keys under the prefix are kept and never rewritten', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString('piccraft.settings.future_key', 'keep me');
    await prefs.setInt('other.feature.count', 7);
    final store = _CountingStore(SharedPreferencesSettingsStore(prefs));
    final repo = await SharedPrefsSettingsRepository.open(store: store);
    await repo.save(repo.load().copyWith(quality: 70));
    await repo.flush();
    final raw = await prefs.getAll();
    expect(raw['piccraft.settings.future_key'], 'keep me');
    expect(raw['other.feature.count'], 7);
    expect(
      store.writes.single.containsKey('piccraft.settings.future_key'),
      isFalse,
    );
    expect(store.writes.single.containsKey('other.feature.count'), isFalse);
  });

  test('corrupt stored values fall back per key only', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString(SettingsKeys.defaultQuality, 'high');
    await prefs.setString(SettingsKeys.themeMode, 'neon');
    await prefs.setString(SettingsKeys.defaultExportFormat, 'png');
    await prefs.setBool(SettingsKeys.removeGps, true);
    final repo = await SharedPrefsSettingsRepository.open();
    final loaded = repo.load();
    expect(loaded.quality, 90);
    expect(loaded.themeMode, SettingsThemeMode.system);
    expect(loaded.exportFormat, ExportFormat.png);
    expect(loaded.removeGps, isTrue);
  });

  test('downgrade keeps a higher schema version and unknown keys', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt(SettingsKeys.schemaVersion, 99);
    await prefs.setString(SettingsKeys.themeMode, 'light');
    await prefs.setString('piccraft.settings.future_key', 'keep me');
    final store = _CountingStore(SharedPreferencesSettingsStore(prefs));
    final repo = await SharedPrefsSettingsRepository.open(store: store);
    await repo.save(repo.load().copyWith(quality: 70));
    await repo.flush();
    final raw = await prefs.getAll();
    expect(raw[SettingsKeys.schemaVersion], 99);
    expect(raw['piccraft.settings.future_key'], 'keep me');
    expect(
      store.writes.single.containsKey(SettingsKeys.schemaVersion),
      isFalse,
    );
  });

  test('non-persistent repository keeps values in memory', () async {
    final repo = NonPersistentSettingsRepository();
    expect(repo.load(), const SettingsValues());
    await repo.save(_values);
    await repo.flush();
    expect(repo.load(), _values);
  });
}
