import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/haptics_service.dart';
import '../../core/ui/material_export.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';

/// Scaffold around the three tab branches, with the bottom navigation bar.
class MainShell extends ConsumerWidget {
  /// Creates the tab shell.
  const MainShell({super.key, required this.navigationShell});

  /// The go_router shell state.
  final StatefulNavigationShell navigationShell;

  static final List<({IconData icon, String label})> _items = [
    (icon: AppIcons.home, label: AppStrings.navHome),
    (icon: AppIcons.history, label: AppStrings.navHistory),
    (icon: AppIcons.settings, label: AppStrings.navSettings),
  ];

  void _onTap(WidgetRef ref, int index) {
    ref.read(hapticsServiceProvider).selection();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        if (navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: navigationShell.currentIndex,
          onTap: (index) => _onTap(ref, index),
          items: _items,
        ),
      ),
    );
  }
}
