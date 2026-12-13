import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/export/application/export_progress_controller.dart';
import 'package:piccraft/features/export/application/export_progress_source.dart';
import 'package:piccraft/features/export/application/export_providers.dart';
import 'package:piccraft/features/export/application/simulated_export_progress_source.dart';

class FakeSource implements ExportProgressSource {
  FakeSource();

  final StreamController<ExportProgress> _controller =
      StreamController<ExportProgress>.broadcast();
  bool wasClosed = false;

  void emit(double fraction) => _controller.add(
    ExportProgress(
      fraction: fraction,
      stage: SimulatedExportProgressSource.stageFor(fraction),
    ),
  );

  void finish() => _controller.close();

  @override
  Stream<ExportProgress> stream() {
    _controller.onCancel = () => wasClosed = true;
    return _controller.stream;
  }
}

void main() {
  late FakeSource source;
  late ProviderContainer container;

  ExportProgressState state() => container.read(exportProgressControllerProvider);

  setUp(() {
    source = FakeSource();
    container = ProviderContainer(
      overrides: [exportProgressSourceProvider.overrideWithValue(source)],
    );
    container.listen(exportProgressControllerProvider, (_, _) {});
  });

  tearDown(() {
    container.dispose();
    if (!source.wasClosed) {
      source.finish();
    }
  });

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  test('starts running at zero', () {
    expect(state().status, ExportProgressStatus.running);
    expect(state().fraction, 0);
    expect(state().stage, 'Preparing image...');
  });

  test('events update fraction, percent and stage', () async {
    source.emit(0.65);
    await pump();
    expect(state().fraction, closeTo(0.65, 0.001));
    expect(state().percent, 65);
    expect(state().stage, 'Encoding output...');
  });

  test('stage thresholds follow the fractions', () {
    expect(SimulatedExportProgressSource.stageFor(0), 'Preparing image...');
    expect(SimulatedExportProgressSource.stageFor(0.2), 'Applying edits...');
    expect(SimulatedExportProgressSource.stageFor(0.5), 'Encoding output...');
    expect(SimulatedExportProgressSource.stageFor(0.9), 'Saving to PicCraft...');
    expect(SimulatedExportProgressSource.stageFor(1), 'Saving to PicCraft...');
  });

  test('closing the source completes at 100 percent', () async {
    source.emit(1);
    source.finish();
    await pump();
    expect(state().status, ExportProgressStatus.completed);
    expect(state().fraction, 1);
    expect(state().percent, 100);
  });

  test('cancel stops events and ignores later ones', () async {
    source.emit(0.3);
    await pump();
    container.read(exportProgressControllerProvider.notifier).cancel();
    expect(state().status, ExportProgressStatus.cancelled);

    source.emit(0.8);
    await pump();
    expect(state().fraction, closeTo(0.3, 0.001));
    expect(source.wasClosed, isTrue);
  });

  test('the simulated source ends at exactly 1 and never decreases', () async {
    final fractions = <double>[];
    await for (final event in SimulatedExportProgressSource(
      duration: const Duration(milliseconds: 200),
      tick: const Duration(milliseconds: 50),
    ).stream()) {
      fractions.add(event.fraction);
    }
    expect(fractions.last, 1);
    for (var i = 1; i < fractions.length; i++) {
      expect(fractions[i], greaterThanOrEqualTo(fractions[i - 1]));
    }
  });
}
