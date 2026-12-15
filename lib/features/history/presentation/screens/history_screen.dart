import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../application/history_controller.dart';
import '../../domain/history_entry.dart';
import '../widgets/clear_history_dialog.dart';
import '../widgets/history_filter_tabs.dart';
import '../widgets/history_item_sheet.dart';
import '../widgets/history_item_tile.dart';
import '../widgets/history_options_sheet.dart';
import '../widgets/history_search_field.dart';

/// History tab: search, filter, sort and act on past edits.
class HistoryScreen extends ConsumerStatefulWidget {
  /// Creates the History screen.
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _openItemSheet(HistoryEntry entry) {
    return showHistoryItemSheet(
      context,
      entry: entry,
      onOpen: () => goToEditor(context, fileName: entry.fileName),
      onDelete: () =>
          ref.read(historyControllerProvider.notifier).deleteEntry(entry.id),
    );
  }

  Future<void> _openOptions() {
    return showHistoryOptionsSheet(
      context,
      sort: ref.read(historyControllerProvider).sort,
      onSort: (sort) {
        ref.read(hapticsServiceProvider).selection();
        ref.read(historyControllerProvider.notifier).setSort(sort);
      },
      onClearHistory: _clearHistory,
    );
  }

  Future<void> _clearHistory() async {
    final confirmed = await confirmClearHistory(context);
    if (!confirmed) {
      return;
    }
    _searchController.clear();
    ref.read(historyControllerProvider.notifier)
      ..clearQuery()
      ..clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final state = ref.watch(historyControllerProvider);
    final groups = ref.watch(historyGroupsProvider);
    final visible = ref.watch(visibleHistoryProvider);

    final rows = <_HistoryRow>[];
    for (final group in groups) {
      rows.add(_HistoryHeaderRow(group.label));
      for (final entry in group.entries) {
        rows.add(_HistoryEntryRow(entry));
      }
    }

    return Column(
      children: [
        AppTopBar(
          title: AppStrings.historyTitle,
          actions: [
            AppIconButton(
              icon: AppIcons.search,
              semanticLabel: AppStrings.searchHistory,
              visualSize: 44,
              onPressed: _searchFocus.requestFocus,
            ),
            AppIconButton(
              icon: AppIcons.moreVertical,
              semanticLabel: AppStrings.historyOptionsLabel,
              visualSize: 44,
              onPressed: _openOptions,
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.gutterSm,
          ),
          decoration: BoxDecoration(
            color: tokens.background,
            border: Border(bottom: BorderSide(color: tokens.outline)),
          ),
          child: Column(
            children: [
              HistorySearchField(
                controller: _searchController,
                focusNode: _searchFocus,
                onChanged: (value) => ref
                    .read(historyControllerProvider.notifier)
                    .setQuery(value),
                onClear: () {
                  _searchController.clear();
                  ref.read(historyControllerProvider.notifier).clearQuery();
                },
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              HistoryFilterTabs(
                selected: state.filter,
                onSelected: (filter) {
                  ref.read(hapticsServiceProvider).selection();
                  ref
                      .read(historyControllerProvider.notifier)
                      .setFilter(filter);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: _HistoryBody(
            allEmpty: state.entries.isEmpty,
            visibleEmpty: visible.isEmpty,
            rows: rows,
            onOpenEntry: (entry) =>
                goToEditor(context, fileName: entry.fileName),
            onMoreEntry: _openItemSheet,
          ),
        ),
      ],
    );
  }
}

class _HistoryBody extends StatelessWidget {
  const _HistoryBody({
    required this.allEmpty,
    required this.visibleEmpty,
    required this.rows,
    required this.onOpenEntry,
    required this.onMoreEntry,
  });

  final bool allEmpty;
  final bool visibleEmpty;
  final List<_HistoryRow> rows;
  final ValueChanged<HistoryEntry> onOpenEntry;
  final ValueChanged<HistoryEntry> onMoreEntry;

  @override
  Widget build(BuildContext context) {
    if (allEmpty) {
      return const SingleChildScrollView(
        child: AppEmptyState(
          icon: AppIcons.history,
          title: AppStrings.noHistory,
          message: AppStrings.noHistoryBody,
        ),
      );
    }
    if (visibleEmpty) {
      return const SingleChildScrollView(
        child: AppEmptyState(
          icon: AppIcons.search,
          title: AppStrings.noMatchingImages,
          message: AppStrings.noMatchingImagesBody,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterLg),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        return switch (row) {
          _HistoryHeaderRow() => AppSectionHeader(label: row.label),
          _HistoryEntryRow() => HistoryItemTile(
            entry: row.entry,
            onTap: () => onOpenEntry(row.entry),
            onMore: () => onMoreEntry(row.entry),
          ),
        };
      },
    );
  }
}

sealed class _HistoryRow {
  const _HistoryRow();
}

class _HistoryHeaderRow extends _HistoryRow {
  const _HistoryHeaderRow(this.label);

  final String label;
}

class _HistoryEntryRow extends _HistoryRow {
  const _HistoryEntryRow(this.entry);

  final HistoryEntry entry;
}
