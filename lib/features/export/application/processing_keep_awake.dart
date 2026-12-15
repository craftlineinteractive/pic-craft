import 'dart:developer';

import '../../../core/services/keep_awake_service.dart';

/// Keeps the screen awake for one processing job and always releases it.
class ProcessingKeepAwake {
  /// Creates a job hook using the [enabled] snapshot read at job start.
  ProcessingKeepAwake({required this.service, required this.enabled});

  /// Wakelock service used for the job.
  final KeepAwakeService service;

  /// Whether the Keep Screen Awake setting was on when the job started.
  final bool enabled;

  bool _wanted = false;
  Future<void>? _starting;

  /// Whether the hook currently holds or is acquiring the lock.
  bool get isEngaged => _wanted || _starting != null;

  /// Enables the lock when the setting was on at job start.
  Future<void> start() async {
    if (!enabled || _wanted || _starting != null) {
      return;
    }
    _wanted = true;
    final future = _enableThenReleaseIfCancelled();
    _starting = future;
    await future;
    _starting = null;
  }

  Future<void> _enableThenReleaseIfCancelled() async {
    try {
      await service.enable();
    } catch (error) {
      log('Keep awake enable failed.', name: 'piccraft.export', error: error);
    }
    if (!_wanted) {
      await _disable();
    }
  }

  /// Releases the lock if held; safe to call more than once.
  Future<void> release() async {
    if (!_wanted) {
      return;
    }
    _wanted = false;
    final starting = _starting;
    if (starting != null) {
      await starting;
      return;
    }
    await _disable();
  }

  /// Releases the lock when the job controller is disposed.
  Future<void> dispose() => release();

  Future<void> _disable() async {
    try {
      await service.disable();
    } catch (error) {
      log('Keep awake disable failed.', name: 'piccraft.export', error: error);
    }
  }
}
