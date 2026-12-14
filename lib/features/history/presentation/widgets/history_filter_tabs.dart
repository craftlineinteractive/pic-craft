import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_pill_chip.dart';
import '../../application/history_controller.dart';
import '../../../../app/theme/app_spacing.dart';

/// Horizontally scrollable filter chips.
class HistoryFilterTabs extends StatelessWidget {
  /// Creates the filter tabs.
  const HistoryFilterTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Active filter.
  final HistoryFilter selected;

  /// Called with the tapped filter.
  final ValueChanged<HistoryFilter> onSelected;

  static const Map<HistoryFilter, String> _labels = {
    HistoryFilter.all: AppStrings.filterAll,
    HistoryFilter.edited: AppStrings.filterEdited,
    HistoryFilter.exported: AppStrings.filterExported,
    HistoryFilter.favorites: AppStrings.filterFavorites,
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in HistoryFilter.values) ...[
            if (filter != HistoryFilter.values.first)
              const SizedBox(width: AppSpacing.gutterTiny),
            AppPillChip(
              label: _labels[filter]!,
              selected: selected == filter,
              onTap: () => onSelected(filter),
            ),
          ],
        ],
      ),
    );
  }
}
