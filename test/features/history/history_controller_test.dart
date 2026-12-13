import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/utils/date_label.dart';
import 'package:piccraft/features/history/application/history_controller.dart';
import 'package:piccraft/features/history/domain/history_entry.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  test('default state has seven entries in three groups', () {
    final state = container.read(historyControllerProvider);
    expect(state.entries.length, 7);
    expect(state.filter, HistoryFilter.all);
    expect(state.sort, HistorySort.newest);

    final groups = container.read(historyGroupsProvider);
    expect(groups.map((group) => group.label), [
      AppStrings.groupToday,
      AppStrings.groupYesterday,
      AppStrings.groupEarlier,
    ]);
    expect(groups.first.entries.length, 2);
  });

  test('favorites filter keeps two entries', () {
    container
        .read(historyControllerProvider.notifier)
        .setFilter(HistoryFilter.favorites);
    final visible = container.read(visibleHistoryProvider);
    expect(visible.length, 2);
    expect(
      visible.every(
        (entry) => entry.categories.contains(HistoryCategory.favorites),
      ),
      isTrue,
    );
  });

  test('search matches file name, action and format', () {
    final notifier = container.read(historyControllerProvider.notifier);

    notifier.setQuery('mountain');
    expect(container.read(visibleHistoryProvider).length, 1);

    notifier.setQuery('converted');
    expect(container.read(visibleHistoryProvider).length, 1);

    notifier.setQuery('png');
    expect(container.read(visibleHistoryProvider).length, 2);

    notifier.setQuery('nothing here');
    expect(container.read(visibleHistoryProvider), isEmpty);

    notifier.clearQuery();
    expect(container.read(visibleHistoryProvider).length, 7);
  });

  test('oldest sort reverses the order and the groups', () {
    container
        .read(historyControllerProvider.notifier)
        .setSort(HistorySort.oldest);

    final visible = container.read(visibleHistoryProvider);
    expect(visible.first.id, 'ceramic_detail');
    final groups = container.read(historyGroupsProvider);
    expect(groups.first.label, AppStrings.groupEarlier);
    expect(groups.last.label, AppStrings.groupToday);
  });

  test('delete removes one entry and clear removes all', () {
    final notifier = container.read(historyControllerProvider.notifier);
    notifier.deleteEntry('mountain_landscape');
    expect(container.read(historyControllerProvider).entries.length, 6);

    notifier.clearAll();
    expect(container.read(historyControllerProvider).entries, isEmpty);
    expect(container.read(visibleHistoryProvider), isEmpty);
  });

  group('date labels', () {
    final now = DateTime(2026, 12, 12, 18, 0);

    test('groups today, yesterday and earlier', () {
      expect(
        DateLabel.groupLabel(DateTime(2026, 12, 12, 1), now: now),
        'Today',
      );
      expect(
        DateLabel.groupLabel(DateTime(2026, 12, 11, 23), now: now),
        'Yesterday',
      );
      expect(
        DateLabel.groupLabel(DateTime(2026, 12, 9, 12), now: now),
        'Earlier',
      );
    });

    test('formats entry labels', () {
      expect(
        DateLabel.entryLabel(DateTime(2026, 12, 12, 16, 30), now: now),
        'Today, 4:30 PM',
      );
      expect(
        DateLabel.entryLabel(DateTime(2026, 12, 11, 16, 30), now: now),
        'Yesterday',
      );
      expect(
        DateLabel.entryLabel(DateTime(2026, 12, 9, 16, 30), now: now),
        'Dec 9',
      );
    });

    test('handles midnight and noon', () {
      expect(DateLabel.timeLabel(DateTime(2026, 12, 12)), '12:00 AM');
      expect(DateLabel.timeLabel(DateTime(2026, 12, 12, 12)), '12:00 PM');
    });
  });
}
