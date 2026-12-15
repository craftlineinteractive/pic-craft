import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart'
    as settings;

import '../../support/settings_test_support.dart';

ExportDraft _draft({
  String source = 'mountain_landscape.jpg',
  bool changed = false,
}) {
  final session = EditorSession.fromFileName(source);
  return ExportDraft(
    session: session,
    edits: EditorEdits.initial(session: session),
    hasChanges: changed,
  );
}

void main() {
  late ProviderContainer container;

  ExportFlowState state() => container.read(exportFlowControllerProvider);
  ExportFlowController controller() =>
      container.read(exportFlowControllerProvider.notifier);

  setUp(() {
    container = settingsTestContainer();
    container.listen(exportFlowControllerProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  test('starts empty and reports no draft', () {
    expect(state().hasDraft, isFalse);
    expect(state().job, isNull);
  });

  test('begin takes the format and base name from the source', () {
    controller().begin(_draft());
    expect(state().hasDraft, isTrue);
    expect(state().format, ExportFormat.jpg);
    expect(state().fileName, 'mountain_landscape');
    expect(state().job, isNull);
  });

  test('begin follows an explicit Settings format', () {
    container
        .read(settingsControllerProvider.notifier)
        .setExportFormat(settings.ExportFormat.png);
    controller().begin(_draft(source: 'mountain_landscape.jpg'));
    expect(state().format, ExportFormat.png);
  });

  test('begin follows the source format when Original is set', () {
    controller().begin(_draft(source: 'portrait_image.webp'));
    expect(state().format, ExportFormat.webp);
  });

  test('format and name changes are kept', () {
    controller().begin(_draft());
    controller().setFormat(ExportFormat.webp);
    controller().setFileName('my_craft');
    expect(state().format, ExportFormat.webp);
    expect(state().fileName, 'my_craft');
  });

  test('startJob builds a job with the estimate', () {
    controller().begin(_draft());
    controller().setFormat(ExportFormat.jpg);
    final job = controller().startJob();
    expect(job, isNotNull);
    expect(job!.fullFileName, 'mountain_landscape.jpg');
    expect(job.estimatedBytes, 4800000);
    expect(job.infoLabel, 'JPG · 4000 × 3000 px · 4.8 MB');
    expect(state().job?.id, job.id);
  });

  test('the quality setting changes the estimate', () {
    container.read(settingsControllerProvider.notifier).setQuality(100);
    controller().begin(_draft());
    final job = controller().startJob();
    expect(job!.estimatedBytes, greaterThan(4800000));
  });

  test('markCompleted answers once per job id', () {
    expect(controller().markCompleted('a'), isTrue);
    expect(controller().markCompleted('a'), isFalse);
    expect(controller().markCompleted('b'), isTrue);
  });

  test('reset clears the form and keeps completed ids', () {
    controller().begin(_draft());
    controller().startJob();
    controller().markCompleted('a');
    controller().reset();
    expect(state().hasDraft, isFalse);
    expect(state().job, isNull);
    expect(controller().markCompleted('a'), isFalse);
  });

  test('base name drops only the last extension', () {
    expect(ExportFlowController.baseName('a.b.png'), 'a.b');
    expect(ExportFlowController.baseName('noext'), 'noext');
  });
}
