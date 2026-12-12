import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../history/application/history_controller.dart';
import '../../history/domain/history_entry.dart';

/// The four newest history entries, ignoring the History search, filter and
/// sort choices.
final recentImagesProvider = Provider<List<HistoryEntry>>((ref) {
  final entries = ref.watch(
    historyControllerProvider.select((state) => state.entries),
  );
  final sorted = [...entries]
    ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return sorted.take(4).toList();
});
