import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/settings/data/settings_write_queue.dart';

void main() {
  test('50 rapid saves coalesce to the final snapshot', () async {
    final writes = <Map<String, Object?>>[];
    final stored = <String, Object?>{'value': 0};
    final queue = SettingsWriteQueue(
      initialPersisted: stored,
      write: (changes) async {
        writes.add(Map<String, Object?>.of(changes));
        stored.addAll(changes);
        await Future<void>.delayed(Duration.zero);
      },
    );
    final saves = <Future<void>>[];
    for (var i = 1; i <= 50; i++) {
      saves.add(queue.save({'value': i}));
    }
    await Future.wait(saves);
    await queue.flush();
    expect(stored['value'], 50);
    expect(queue.isDirty, isFalse);
    expect(writes.length, lessThan(10));
    expect(writes.length, lessThan(50));
  });

  test(
    'a failed write stays dirty and the next save persists latest',
    () async {
      final writes = <Map<String, Object?>>[];
      final stored = <String, Object?>{'a': 0, 'b': 0};
      var fail = true;
      final queue = SettingsWriteQueue(
        initialPersisted: stored,
        write: (changes) async {
          writes.add(Map<String, Object?>.of(changes));
          if (fail) {
            fail = false;
            throw StateError('disk full');
          }
          stored.addAll(changes);
        },
      );
      await queue.save({'a': 1, 'b': 1});
      expect(queue.isDirty, isTrue);
      expect(writes, hasLength(1));
      await queue.save({'a': 2, 'b': 2});
      await queue.flush();
      expect(queue.isDirty, isFalse);
      expect(writes, hasLength(2));
      expect(writes.last, {'a': 2, 'b': 2});
      expect(stored, {'a': 2, 'b': 2});
    },
  );

  test('flush waits for an in-flight write', () async {
    final writes = <Map<String, Object?>>[];
    final gate = Completer<void>();
    final queue = SettingsWriteQueue(
      initialPersisted: {'value': 0},
      write: (changes) {
        writes.add(Map<String, Object?>.of(changes));
        return gate.future;
      },
    );
    final saving = queue.save({'value': 1});
    await Future<void>.delayed(Duration.zero);
    var flushed = false;
    final flushing = queue.flush().then((_) => flushed = true);
    await Future<void>.delayed(Duration.zero);
    expect(flushed, isFalse);
    expect(writes, hasLength(1));
    gate.complete();
    await flushing;
    await saving;
    expect(flushed, isTrue);
    expect(queue.isDirty, isFalse);
    expect(writes.single, {'value': 1});
  });

  test('flush retries once after a failure and never throws', () async {
    var writes = 0;
    final queue = SettingsWriteQueue(
      initialPersisted: {'value': 0},
      write: (changes) async {
        writes++;
        throw StateError('always fails');
      },
    );
    await queue.save({'value': 1});
    expect(writes, 1);
    expect(queue.isDirty, isTrue);
    await expectLater(queue.flush(), completes);
    expect(writes, 2);
    expect(queue.isDirty, isTrue);
  });

  test('flush retry succeeds and clears the dirty state', () async {
    var fail = true;
    final stored = <String, Object?>{'value': 0};
    final queue = SettingsWriteQueue(
      initialPersisted: stored,
      write: (changes) async {
        if (fail) {
          fail = false;
          throw StateError('first fails');
        }
        stored.addAll(changes);
      },
    );
    await queue.save({'value': 3});
    expect(queue.isDirty, isTrue);
    await queue.flush();
    expect(stored['value'], 3);
    expect(queue.isDirty, isFalse);
  });

  test(
    'a newer snapshot replaces older pending snapshots during a write',
    () async {
      final writes = <Map<String, Object?>>[];
      final gates = <Completer<void>>[];
      final queue = SettingsWriteQueue(
        initialPersisted: {'value': 'start'},
        write: (changes) {
          writes.add(Map<String, Object?>.of(changes));
          final gate = Completer<void>();
          gates.add(gate);
          return gate.future;
        },
      );
      final first = queue.save({'value': 'A'});
      await Future<void>.delayed(Duration.zero);
      final second = queue.save({'value': 'B'});
      final third = queue.save({'value': 'C'});
      gates.first.complete();
      await Future<void>.delayed(Duration.zero);
      expect(writes, hasLength(2));
      expect(writes.last, {'value': 'C'});
      gates.last.complete();
      await Future.wait([first, second, third]);
      await queue.flush();
      expect(writes, hasLength(2));
      expect(queue.isDirty, isFalse);
    },
  );

  test('changed keys are written in stable sorted order', () async {
    final keyOrders = <List<String>>[];
    final queue = SettingsWriteQueue(
      initialPersisted: {'z': 0, 'a': 0},
      write: (changes) async {
        keyOrders.add(changes.keys.toList());
      },
    );
    await queue.save({'z': 1, 'a': 1});
    await queue.flush();
    expect(keyOrders.single, ['a', 'z']);
  });

  test('awaited flush leaves no dirty snapshot', () async {
    final stored = <String, Object?>{'value': 0};
    final queue = SettingsWriteQueue(
      initialPersisted: stored,
      write: (changes) async => stored.addAll(changes),
    );
    final saving = queue.save({'value': 9});
    await queue.flush();
    await saving;
    expect(queue.isDirty, isFalse);
    expect(stored['value'], 9);
  });
}
