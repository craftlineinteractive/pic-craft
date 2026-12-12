import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/material_export.dart';
import '../../features/editor/presentation/screens/editor_placeholder_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/premium/presentation/screens/premium_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import 'main_shell.dart';
import 'routes.dart';

/// The app router. Created once and kept for the app lifetime.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: AppRoutes.homeName,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                name: AppRoutes.historyName,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: AppRoutes.settingsName,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.premium,
        name: AppRoutes.premiumName,
        builder: (context, state) => const PremiumScreen(),
      ),
      GoRoute(
        path: AppRoutes.editor,
        name: AppRoutes.editorName,
        builder: (context, state) =>
            EditorPlaceholderScreen(fileName: state.extra as String?),
      ),
    ],
  );
});

/// Navigates to the Premium screen.
void goToPremium(BuildContext context) =>
    context.pushNamed(AppRoutes.premiumName);

/// Navigates to the editor, optionally with a file name.
void goToEditor(BuildContext context, {String? fileName}) {
  context.pushNamed(AppRoutes.editorName, extra: fileName);
}
