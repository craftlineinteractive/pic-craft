import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/material_export.dart';
import 'settings_controller.dart';

/// Flushes pending Settings writes when the app leaves the foreground.
class SettingsLifecycleFlusher extends ConsumerStatefulWidget {
  /// Creates the flusher around [child].
  const SettingsLifecycleFlusher({super.key, required this.child});

  /// App content below the flusher.
  final Widget child;

  @override
  ConsumerState<SettingsLifecycleFlusher> createState() =>
      _SettingsLifecycleFlusherState();
}

class _SettingsLifecycleFlusherState
    extends ConsumerState<SettingsLifecycleFlusher>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      unawaited(ref.read(settingsControllerProvider.notifier).flush());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
