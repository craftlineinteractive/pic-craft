import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_label.dart';
import '../data/mock/history_mock_data.dart';
import '../domain/history_entry.dart';

/// Filter options of the History list.
enum HistoryFilter {
  /// Every entry.
  all,

  /// Edited entries.
  edited,

  /// Exported entries.
  exported,

  /// Favourite entries.
  favorites,
}

/// Sort orders of the History list.
enum HistorySort {
  /// Newest first.
  newest,

  /// Oldest first.
  oldest,
}

/// State of the History screen.
class HistoryState {
  /// Creates the state.
  const HistoryState({
    required this.entries,
    this.query = '',
    this.filter = HistoryFilter.all,
    this.sort = HistorySort.newest,
  });

  /// All entries, in memory.
  final List<HistoryEntry> entries;

  /// Search text.
  final String query;

  /// Active filter.
  final HistoryFilter filter;

  /// Active sort order.
  final HistorySort sort;

  /// Returns a copy with the given fields replaced.
  HistoryState copyWith({
    List<HistoryEntry>? entries,
    String? query,
    HistoryFilter? filter,
    HistorySort? sort,
  }) {
    return HistoryState(
      entries: entries ?? this.entries,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
    );
  }
}

/// A group of entries under one date label.
class HistoryGroup {
  /// Creates a group.
  const HistoryGroup({required this.label, required this.entries});

  /// Group label: Today, Yesterday or Earlier.
  final String label;

  /// Entries in the group.
  final List<HistoryEntry> entries;
}

/// In-memory History state. Nothing is persisted in the UI phase.
class HistoryController extends Notifier<HistoryState> {
  @override
  HistoryState build() => HistoryState(entries: historyMockEntries());

  /// Sets the search text.
  void setQuery(String query) => state = state.copyWith(query: query);

  /// Clears the search text.
  void clearQuery() => state = state.copyWith(query: '');

  /// Sets the active filter.
  void setFilter(HistoryFilter filter) =>
      state = state.copyWith(filter: filter);

  /// Sets the sort order.
  void setSort(HistorySort sort) => state = state.copyWith(sort: sort);

  /// Adds [entry] at the top of the list. The list keeps the active sort.
  void addEntry(HistoryEntry entry) {
    state = state.copyWith(entries: [entry, ...state.entries]);
  }

  /// Removes one entry.
  void deleteEntry(String id) => state = state.copyWith(
    entries: state.entries.where((entry) => entry.id != id).toList(),
  );

  /// Removes every entry.
  void clearAll() => state = state.copyWith(entries: const []);
}

/// The History state.
final historyControllerProvider =
    NotifierProvider<HistoryController, HistoryState>(HistoryController.new);

/// Entries after the search and filter are applied, in the chosen order.
final visibleHistoryProvider = Provider<List<HistoryEntry>>((ref) {
  final state = ref.watch(historyControllerProvider);
  final query = state.query.trim().toLowerCase();
  final entries = state.entries.where((entry) {
    if (!_matchesFilter(entry, state.filter)) {
      return false;
    }
    if (query.isEmpty) {
      return true;
    }
    return entry.fileName.toLowerCase().contains(query) ||
        entry.action.label.toLowerCase().contains(query) ||
        entry.format.label.toLowerCase().contains(query);
  }).toList();

  entries.sort(
    state.sort == HistorySort.newest
        ? (a, b) => b.timestamp.compareTo(a.timestamp)
        : (a, b) => a.timestamp.compareTo(b.timestamp),
  );
  return entries;
});

/// Visible entries grouped by date label, in the order of the active sort.
final historyGroupsProvider = Provider<List<HistoryGroup>>((ref) {
  final entries = ref.watch(visibleHistoryProvider);
  final groups = <String, List<HistoryEntry>>{};
  for (final entry in entries) {
    final label = DateLabel.groupLabel(entry.timestamp);
    groups.putIfAbsent(label, () => []).add(entry);
  }
  return groups.entries
      .map((group) => HistoryGroup(label: group.key, entries: group.value))
      .toList();
});

bool _matchesFilter(HistoryEntry entry, HistoryFilter filter) {
  return switch (filter) {
    HistoryFilter.all => true,
    HistoryFilter.edited => entry.categories.contains(HistoryCategory.edited),
    HistoryFilter.exported => entry.categories.contains(
      HistoryCategory.exported,
    ),
    HistoryFilter.favorites => entry.categories.contains(
      HistoryCategory.favorites,
    ),
  };
}
