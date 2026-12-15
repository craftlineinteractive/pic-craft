import '../domain/settings_values.dart';
import 'settings_repository.dart';

/// In-memory Settings repository used as a startup fallback and test double.
class NonPersistentSettingsRepository implements SettingsRepository {
  /// Creates an in-memory repository, optionally starting from [initial].
  NonPersistentSettingsRepository([
    SettingsValues initial = const SettingsValues(),
  ]) : _values = initial;

  SettingsValues _values;

  @override
  SettingsValues load() => _values;

  @override
  Future<void> save(SettingsValues values) async {
    _values = values;
  }

  @override
  Future<void> flush() async {}
}
