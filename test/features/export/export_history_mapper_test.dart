import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/export/domain/export_history_mapper.dart';
import 'package:piccraft/features/export/domain/export_job.dart';
import 'package:piccraft/features/history/application/history_controller.dart';
import 'package:piccraft/features/history/domain/history_entry.dart';

ExportJob _job({
  required bool changed,
  required ExportFormat format,
  String source = 'mountain_landscape.jpg',
}) {
  final session = EditorSession.fromFileName(source);
  final edits = EditorEdits.initial(session: session);
  return ExportJob(
    id: 'job1',
    draft: ExportDraft(session: session, edits: edits, hasChanges: changed),
    format: format,
    fileName: 'mountain_landscape',
    estimatedBytes: 4800000,
  );
}

void main() {
  test('an edited job is Edited and exported+edited', () {
    final entry = ExportHistoryMapper.toEntry(
      _job(changed: true, format: ExportFormat.png),
    );
    expect(entry.action, HistoryAction.edited);
    expect(entry.action.label, 'Edited');
    expect(entry.categories, {
      HistoryCategory.exported,
      HistoryCategory.edited,
    });
    expect(entry.fileName, 'mountain_landscape.png');
    expect(entry.format, HistoryFormat.png);
  });

  test('a format change alone is Converted', () {
    final entry = ExportHistoryMapper.toEntry(
      _job(changed: false, format: ExportFormat.png),
    );
    expect(entry.action, HistoryAction.converted);
    expect(entry.categories, {HistoryCategory.exported});
  });

  test('an unchanged JPG source is Exported', () {
    final entry = ExportHistoryMapper.toEntry(
      _job(changed: false, format: ExportFormat.jpg),
    );
    expect(entry.action, HistoryAction.exported);
    expect(entry.action.label, 'Exported');
  });

  test('the entry carries the estimate, thumbnail and id', () {
    final source = _job(changed: false, format: ExportFormat.jpg);
    final entry = ExportHistoryMapper.toEntry(source);
    expect(entry.id, 'export_job1');
    expect(entry.sizeBytes, 4800000);
    expect(entry.thumbnailAsset, source.draft.session.assetPath);
  });

  test('a PNG source exported as PNG is Exported', () {
    final entry = ExportHistoryMapper.toEntry(
      _job(changed: false, format: ExportFormat.png, source: 'city_photo.png'),
    );
    expect(entry.action, HistoryAction.exported);
  });

  test('the history controller adds the entry on top', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final entry = ExportHistoryMapper.toEntry(
      _job(changed: false, format: ExportFormat.jpg),
    );
    container.read(historyControllerProvider.notifier).addEntry(entry);
    final entries = container.read(historyControllerProvider).entries;
    expect(entries.first.id, 'export_job1');
    expect(entries, hasLength(8));
  });
}
