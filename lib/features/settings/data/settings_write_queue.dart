import 'dart:async';
import 'dart:developer' as developer;

/// Serialized, coalescing writer for settings snapshots.
class SettingsWriteQueue {
  /// Creates a queue that starts from [initialPersisted].
  ///
  /// [write] receives only the changed keys, in sorted order.
  SettingsWriteQueue({
    required Map<String, Object?> initialPersisted,
    required this.write,
  }) : _persisted = Map.unmodifiable(initialPersisted);

  /// Receives only changed keys, in sorted order.
  final Future<void> Function(Map<String, Object?> changes) write;
  final List<Completer<void>> _waiters = [];

  Map<String, Object?> _persisted;
  Map<String, Object?>? _pending;
  bool _draining = false;

  /// True when the latest snapshot is not persisted yet.
  bool get isDirty => _pending != null;

  /// Queues [snapshot]; older pending snapshots are replaced.
  Future<void> save(Map<String, Object?> snapshot) {
    _pending = Map<String, Object?>.unmodifiable(snapshot);
    return _waitForDrain();
  }

  /// Waits for pending writes, with at most one retry after a failure.
  Future<void> flush() async {
    if (_draining) {
      await _waitForDrain();
    }
    if (_pending == null) {
      return;
    }
    await _waitForDrain();
  }

  Future<void> _waitForDrain() {
    final completer = Completer<void>();
    _waiters.add(completer);
    _kick();
    return completer.future;
  }

  void _kick() {
    if (_draining) {
      return;
    }
    _draining = true;
    unawaited(_drain());
  }

  Future<void> _drain() async {
    try {
      while (_pending != null) {
        final target = _pending!;
        final changes = _diff(_persisted, target);
        if (changes.isEmpty) {
          _persisted = target;
          _pending = null;
          break;
        }
        try {
          await write(changes);
        } catch (error) {
          developer.log(
            'Settings write failed; snapshot stays dirty.',
            name: 'piccraft.settings',
            error: error,
          );
          break;
        }
        _persisted = target;
        if (identical(_pending, target)) {
          _pending = null;
        }
      }
    } finally {
      _draining = false;
      final waiting = List.of(_waiters);
      _waiters.clear();
      for (final waiter in waiting) {
        if (!waiter.isCompleted) {
          waiter.complete();
        }
      }
    }
  }

  static Map<String, Object?> _diff(
    Map<String, Object?> before,
    Map<String, Object?> after,
  ) {
    final keys = after.keys.toList()..sort();
    final changes = <String, Object?>{};
    for (final key in keys) {
      if (before[key] != after[key]) {
        changes[key] = after[key];
      }
    }
    return changes;
  }
}
