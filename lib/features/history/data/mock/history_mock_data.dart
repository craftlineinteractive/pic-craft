// MOCK - sample history used only by the UI phase. Replaced by stored data in
// the C-series.
import '../../domain/history_entry.dart';

/// Sample history entries, built relative to [now] so the date groups stay
/// correct on any day.
List<HistoryEntry> historyMockEntries({DateTime? now}) {
  final reference = now ?? DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);

  return [
    HistoryEntry(
      id: 'mountain_landscape',
      fileName: 'mountain_landscape.jpg',
      format: HistoryFormat.jpg,
      action: HistoryAction.compressed,
      categories: const {HistoryCategory.exported},
      timestamp: today.add(const Duration(hours: 16, minutes: 30)),
      sizeBytes: 1258291,
      thumbnailAsset: 'assets/images/mock/mock_mountain_landscape.jpg',
    ),
    HistoryEntry(
      id: 'city_photo',
      fileName: 'city_photo.png',
      format: HistoryFormat.png,
      action: HistoryAction.resized,
      categories: const {HistoryCategory.edited},
      timestamp: today.add(const Duration(hours: 14, minutes: 15)),
      sizeBytes: 870400,
      thumbnailAsset: 'assets/images/mock/mock_arch_concrete.jpg',
    ),
    HistoryEntry(
      id: 'portrait_image',
      fileName: 'portrait_image.webp',
      format: HistoryFormat.webp,
      action: HistoryAction.converted,
      categories: const {HistoryCategory.exported, HistoryCategory.favorites},
      timestamp: today
          .subtract(const Duration(days: 1))
          .add(const Duration(hours: 11)),
      sizeBytes: 430080,
      thumbnailAsset: 'assets/images/mock/mock_studio_ceramic.jpg',
    ),
    HistoryEntry(
      id: 'alpine_mist_raw',
      fileName: 'alpine_mist_raw.jpg',
      format: HistoryFormat.jpg,
      action: HistoryAction.edited,
      categories: const {HistoryCategory.edited, HistoryCategory.favorites},
      timestamp: today
          .subtract(const Duration(days: 3))
          .add(const Duration(hours: 9, minutes: 20)),
      sizeBytes: 2516582,
      thumbnailAsset: 'assets/images/mock/mock_alpine_mist.jpg',
    ),
    // Extra mock - only here so scrolling and the bottom inset can be checked.
    HistoryEntry(
      id: 'forest_trail',
      fileName: 'forest_trail.jpg',
      format: HistoryFormat.jpg,
      action: HistoryAction.resized,
      categories: const {HistoryCategory.edited},
      timestamp: today
          .subtract(const Duration(days: 5))
          .add(const Duration(hours: 17, minutes: 5)),
      sizeBytes: 1677722,
      thumbnailAsset: 'assets/images/mock/mock_alpine_mist.jpg',
    ),
    // Extra mock.
    HistoryEntry(
      id: 'city_rooftop',
      fileName: 'city_rooftop.png',
      format: HistoryFormat.png,
      action: HistoryAction.edited,
      categories: const {HistoryCategory.edited, HistoryCategory.exported},
      timestamp: today
          .subtract(const Duration(days: 8))
          .add(const Duration(hours: 10, minutes: 40)),
      sizeBytes: 1003520,
      thumbnailAsset: 'assets/images/mock/mock_arch_concrete.jpg',
    ),
    // Extra mock.
    HistoryEntry(
      id: 'ceramic_detail',
      fileName: 'ceramic_detail.jpg',
      format: HistoryFormat.jpg,
      action: HistoryAction.compressed,
      categories: const {HistoryCategory.exported},
      timestamp: today
          .subtract(const Duration(days: 12))
          .add(const Duration(hours: 15, minutes: 25)),
      sizeBytes: 655360,
      thumbnailAsset: 'assets/images/mock/mock_studio_ceramic.jpg',
    ),
  ];
}
