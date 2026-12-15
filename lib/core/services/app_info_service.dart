import 'dart:async';
import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Version text used when the platform lookup fails.
const String unknownAppVersion = 'Unknown';

/// Reads app version information.
abstract interface class AppInfoService {
  /// Returns the application version name.
  Future<String> versionName();
}

/// App info service backed by package_info_plus.
class PackageInfoAppInfoService implements AppInfoService {
  /// Creates the service.
  const PackageInfoAppInfoService();

  @override
  Future<String> versionName() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }
}

/// App version string preloaded before the first frame.
final appVersionProvider = Provider<String>((ref) => unknownAppVersion);

/// App info service used at startup.
final appInfoServiceProvider = Provider<AppInfoService>(
  (ref) => const PackageInfoAppInfoService(),
);

/// Loads the version name with a timeout and a safe fallback.
Future<String> loadAppVersion({
  AppInfoService? service,
  Duration timeout = const Duration(seconds: 2),
}) async {
  try {
    final version = await (service ?? const PackageInfoAppInfoService())
        .versionName()
        .timeout(timeout);
    final trimmed = version.trim();
    return trimmed.isEmpty ? unknownAppVersion : trimmed;
  } catch (error) {
    log('App version lookup failed.', name: 'piccraft.app', error: error);
    return unknownAppVersion;
  }
}
