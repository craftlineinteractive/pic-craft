import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../core/ui/material_export.dart';
import '../core/utils/content_frame.dart';
import '../features/settings/application/settings_lifecycle_flusher.dart';
import 'router/app_router.dart';
import 'state/theme_mode_provider.dart';
import 'theme/app_theme.dart';

/// Root widget: router, themes and the content frame.
class PicCraftApp extends ConsumerWidget {
  /// Creates the app.
  const PicCraftApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    return SettingsLifecycleFlusher(
      child: MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: themeMode,
        routerConfig: router,
        builder: (context, child) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: ContentFrame(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}
