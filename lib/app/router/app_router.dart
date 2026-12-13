import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/material_export.dart';
import '../../features/editor/presentation/screens/editor_screen.dart';
import '../../features/export/application/export_flow_controller.dart';
import '../../features/export/presentation/screens/export_complete_screen.dart';
import '../../features/export/presentation/screens/export_image_screen.dart';
import '../../features/export/presentation/screens/image_processing_screen.dart';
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
            EditorScreen(fileName: state.extra as String?),
      ),
      GoRoute(
        path: AppRoutes.exportImage,
        name: AppRoutes.exportImageName,
        redirect: _guardExport,
        builder: (context, state) => const ExportImageScreen(),
      ),
      GoRoute(
        path: AppRoutes.exportProcessing,
        name: AppRoutes.exportProcessingName,
        redirect: _guardExport,
        builder: (context, state) => const ImageProcessingScreen(),
      ),
      GoRoute(
        path: AppRoutes.exportComplete,
        name: AppRoutes.exportCompleteName,
        redirect: _guardExport,
        builder: (context, state) => const ExportCompleteScreen(),
      ),
    ],
  );
});

/// Sends export routes to Home when no export draft is open.
String? _guardExport(BuildContext context, GoRouterState state) {
  final container = ProviderScope.containerOf(context);
  return container.read(exportFlowControllerProvider).hasDraft
      ? null
      : AppRoutes.home;
}

/// Navigates to the Premium screen.
void goToPremium(BuildContext context) =>
    context.pushNamed(AppRoutes.premiumName);

/// Navigates to the editor, optionally with a file name.
void goToEditor(BuildContext context, {String? fileName}) {
  context.pushNamed(AppRoutes.editorName, extra: fileName);
}
