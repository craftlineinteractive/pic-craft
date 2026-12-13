import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'export_progress_source.dart';
import 'simulated_export_progress_source.dart';

/// Progress source of the processing screen. Tests override this.
final exportProgressSourceProvider = Provider<ExportProgressSource>(
  (ref) => const SimulatedExportProgressSource(),
);
