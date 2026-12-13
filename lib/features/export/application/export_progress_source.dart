import '../../../core/ui/material_export.dart';

/// One progress event of a simulated export.
@immutable
class ExportProgress {
  /// Creates an event.
  const ExportProgress({required this.fraction, required this.stage});

  /// Progress between 0 and 1.
  final double fraction;

  /// Stage text shown next to the percentage.
  final String stage;

  /// Percentage as a whole number.
  int get percent => (fraction * 100).round();
}

/// Source of progress events. The simulated source is the only one in B3.
abstract interface class ExportProgressSource {
  /// Emits fractions from 0 to exactly 1, then closes.
  Stream<ExportProgress> stream();
}
