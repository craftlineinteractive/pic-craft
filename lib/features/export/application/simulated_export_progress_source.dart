import 'dart:async';

import 'export_progress_source.dart';

/// Simulated export progress: about 3.5 s with a 50 ms tick.
class SimulatedExportProgressSource implements ExportProgressSource {
  /// Creates the source.
  const SimulatedExportProgressSource({
    this.duration = const Duration(milliseconds: 3500),
    this.tick = const Duration(milliseconds: 50),
  });

  /// Total run time.
  final Duration duration;

  /// Time between events.
  final Duration tick;

  @override
  Stream<ExportProgress> stream() async* {
    final steps = (duration.inMilliseconds / tick.inMilliseconds).round();
    for (var step = 0; step <= steps; step++) {
      final fraction = step == steps ? 1.0 : step / steps;
      yield ExportProgress(fraction: fraction, stage: stageFor(fraction));
      if (step < steps) {
        await Future<void>.delayed(tick);
      }
    }
  }

  /// Stage text for [fraction].
  static String stageFor(double fraction) {
    if (fraction < 0.20) {
      return 'Preparing image...';
    }
    if (fraction < 0.50) {
      return 'Applying edits...';
    }
    if (fraction < 0.90) {
      return 'Encoding output...';
    }
    return 'Saving to PicCraft...';
  }
}
