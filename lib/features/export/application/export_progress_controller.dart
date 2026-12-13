import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/material_export.dart';
import 'export_progress_source.dart';
import 'export_providers.dart';

/// Status of the simulated processing run.
enum ExportProgressStatus {
  /// Events are still arriving.
  running,

  /// Fraction reached 1.
  completed,

  /// The user cancelled or left the screen.
  cancelled,
}

/// Progress of the simulated export.
@immutable
class ExportProgressState {
  /// Creates the state.
  const ExportProgressState({
    this.status = ExportProgressStatus.running,
    this.fraction = 0,
    this.stage = 'Preparing image...',
  });

  /// Current status.
  final ExportProgressStatus status;

  /// Progress between 0 and 1.
  final double fraction;

  /// Stage text for the current fraction.
  final String stage;

  /// Percentage as a whole number.
  int get percent => (fraction * 100).round();

  /// True while events still arrive.
  bool get isRunning => status == ExportProgressStatus.running;

  /// Returns a copy with the given fields replaced.
  ExportProgressState copyWith({
    ExportProgressStatus? status,
    double? fraction,
    String? stage,
  }) {
    return ExportProgressState(
      status: status ?? this.status,
      fraction: fraction ?? this.fraction,
      stage: stage ?? this.stage,
    );
  }
}

/// Runs one simulated export. Auto-disposed, so leaving the screen stops it.
class ExportProgressController extends Notifier<ExportProgressState> {
  StreamSubscription<ExportProgress>? _subscription;

  @override
  ExportProgressState build() {
    final subscription = ref
        .watch(exportProgressSourceProvider)
        .stream()
        .listen(
          _onEvent,
          onDone: _onDone,
          onError: (Object _) => _onDone(),
        );
    _subscription = subscription;
    ref.onDispose(() {
      _subscription?.cancel();
      _subscription = null;
    });
    return const ExportProgressState();
  }

  void _onEvent(ExportProgress progress) {
    if (!state.isRunning) {
      return;
    }
    state = state.copyWith(
      fraction: progress.fraction.clamp(0, 1).toDouble(),
      stage: progress.stage,
    );
  }

  void _onDone() {
    if (!state.isRunning) {
      return;
    }
    state = state.copyWith(
      status: ExportProgressStatus.completed,
      fraction: 1,
    );
  }

  /// Stops the run and marks it cancelled. Later events are ignored.
  void cancel() {
    if (!state.isRunning) {
      return;
    }
    _subscription?.cancel();
    _subscription = null;
    state = state.copyWith(status: ExportProgressStatus.cancelled);
  }
}

/// Progress of one simulated export run.
final exportProgressControllerProvider =
    NotifierProvider.autoDispose<ExportProgressController, ExportProgressState>(
      ExportProgressController.new,
    );
