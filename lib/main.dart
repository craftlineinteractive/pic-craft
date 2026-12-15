import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app/app.dart';
import 'core/services/app_info_service.dart';
import 'core/ui/material_export.dart';
import 'features/settings/application/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  LucideIcons.forceCompileTimeTreeShaking();
  final settingsFuture = openSettingsRepository();
  final versionFuture = loadAppVersion();
  final settingsRepository = await settingsFuture;
  final appVersion = await versionFuture;
  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        appVersionProvider.overrideWithValue(appVersion),
      ],
      child: const PicCraftApp(),
    ),
  );
}
