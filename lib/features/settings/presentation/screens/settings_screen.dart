import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/state/theme_mode_provider.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/app_info_service.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_settings_group.dart';
import '../../../../core/widgets/app_settings_row.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../application/settings_controller.dart';
import '../../domain/settings_values.dart';
import '../widgets/format_sheet.dart';
import '../widgets/language_sheet.dart';
import '../widgets/premium_membership_card.dart';
import '../widgets/quality_sheet.dart';
import '../widgets/settings_footer.dart';
import '../widgets/theme_sheet.dart';

/// Settings tab: appearance, processing defaults, preferences, purchases,
/// privacy, support and about.
class SettingsScreen extends ConsumerWidget {
  /// Creates the Settings screen.
  const SettingsScreen({super.key});

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.light => AppStrings.light,
    ThemeMode.dark => AppStrings.dark,
    ThemeMode.system => AppStrings.systemDefault,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final values = ref.watch(settingsControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final notifier = ref.read(settingsControllerProvider.notifier);
    final haptics = ref.read(hapticsServiceProvider);
    final appVersion = ref.watch(appVersionProvider);

    return Column(
      children: [
        const AppTopBar(title: AppStrings.settingsTitle),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.gutterLg),
            children: [
              PremiumMembershipCard(
                onManagePremium: () => goToPremium(context),
              ),
              const AppSectionHeader(label: AppStrings.appearance),
              AppSettingsGroup(
                children: [
                  AppSettingsRow(
                    icon: AppIcons.theme,
                    title: AppStrings.theme,
                    value: _themeLabel(themeMode),
                    showChevron: true,
                    onTap: () => showThemeSheet(
                      context,
                      current: themeMode,
                      onSelected: (mode) {
                        haptics.selection();
                        notifier.setThemeMode(settingsThemeModeFor(mode));
                      },
                    ),
                  ),
                  AppSettingsRow(
                    icon: AppIcons.language,
                    title: AppStrings.language,
                    value: values.language,
                    showChevron: true,
                    onTap: () => showLanguageSheet(
                      context,
                      selected: values.language,
                      onSelected: () {
                        haptics.selection();
                        notifier.setLanguage(SettingsValues.defaultLanguageCode);
                      },
                    ),
                  ),
                ],
              ),
              const AppSectionHeader(label: AppStrings.processing),
              AppSettingsGroup(
                children: [
                  AppSettingsRow(
                    icon: AppIcons.image,
                    title: AppStrings.defaultImageQuality,
                    value: '${values.quality}${AppStrings.percent}',
                    useTabularValue: true,
                    showChevron: true,
                    onTap: () => showQualitySheet(
                      context,
                      value: values.quality,
                      onChanged: notifier.setQuality,
                      onClosed: notifier.flush,
                    ),
                  ),
                  AppSettingsRow(
                    icon: AppIcons.fileImage,
                    title: AppStrings.defaultExportFormat,
                    value: values.exportFormat.label,
                    showChevron: true,
                    onTap: () => showFormatSheet(
                      context,
                      selected: values.exportFormat,
                      onSelected: (format) {
                        haptics.selection();
                        notifier.setExportFormat(format);
                      },
                    ),
                  ),
                  AppSwitchRow(
                    icon: AppIcons.preserveMetadata,
                    title: AppStrings.preserveMetadata,
                    subtitle: AppStrings.preserveMetadataBody,
                    value: values.preserveMetadata,
                    onChanged: (value) {
                      notifier.setPreserveMetadata(value);
                      haptics.selection();
                    },
                  ),
                  AppSwitchRow(
                    icon: AppIcons.removeGps,
                    title: AppStrings.removeGps,
                    subtitle: AppStrings.removeGpsBody,
                    value: values.removeGps,
                    onChanged: (value) {
                      notifier.setRemoveGps(value);
                      haptics.selection();
                    },
                  ),
                  const AppSettingsRow(
                    icon: AppIcons.folder,
                    title: AppStrings.saveLocation,
                    value: AppConstants.saveFolder,
                  ),
                  AppSwitchRow(
                    icon: AppIcons.overwrite,
                    title: AppStrings.confirmOverwrite,
                    value: values.confirmOverwrite,
                    onChanged: (value) {
                      notifier.setConfirmOverwrite(value);
                      haptics.selection();
                    },
                  ),
                ],
              ),
              const AppSectionHeader(label: AppStrings.preferences),
              AppSettingsGroup(
                children: [
                  AppSwitchRow(
                    icon: AppIcons.haptics,
                    title: AppStrings.hapticFeedback,
                    subtitle: AppStrings.hapticFeedbackBody,
                    value: values.haptics,
                    onChanged: (value) {
                      notifier.setHaptics(value);
                      haptics.selection();
                    },
                  ),
                  AppSwitchRow(
                    icon: AppIcons.keepAwake,
                    title: AppStrings.keepScreenAwake,
                    subtitle: AppStrings.keepScreenAwakeBody,
                    value: values.keepScreenAwake,
                    onChanged: (value) {
                      notifier.setKeepScreenAwake(value);
                      haptics.selection();
                    },
                  ),
                ],
              ),
              const AppSectionHeader(label: AppStrings.premiumPurchases),
              AppSettingsGroup(
                children: [
                  _comingSoonRow(
                    context,
                    AppIcons.subscription,
                    AppStrings.manageSubscription,
                  ),
                  _comingSoonRow(
                    context,
                    AppIcons.restore,
                    AppStrings.restorePurchases,
                  ),
                  _comingSoonRow(
                    context,
                    AppIcons.receipt,
                    AppStrings.purchaseHistory,
                  ),
                ],
              ),
              const AppSectionHeader(label: AppStrings.privacy),
              AppSettingsGroup(
                children: [
                  _comingSoonRow(
                    context,
                    AppIcons.fileText,
                    AppStrings.privacyPolicy,
                  ),
                  _comingSoonRow(
                    context,
                    AppIcons.lock,
                    AppStrings.dataPermissions,
                  ),
                  _comingSoonRow(
                    context,
                    AppIcons.adPrivacy,
                    AppStrings.adPrivacyChoices,
                  ),
                ],
              ),
              const AppSectionHeader(label: AppStrings.support),
              AppSettingsGroup(
                children: [
                  _comingSoonRow(
                    context,
                    AppIcons.mail,
                    AppStrings.contactSupport,
                  ),
                  _comingSoonRow(context, AppIcons.star, AppStrings.rateApp),
                  _comingSoonRow(context, AppIcons.share, AppStrings.shareApp),
                  _comingSoonRow(context, AppIcons.help, AppStrings.faq),
                ],
              ),
              const AppSectionHeader(label: AppStrings.about),
              AppSettingsGroup(
                children: [
                  AppSettingsRow(
                    icon: AppIcons.tag,
                    title: AppStrings.appVersion,
                    value: appVersion,
                    useTabularValue: true,
                  ),
                  _comingSoonRow(
                    context,
                    AppIcons.scrollText,
                    AppStrings.termsOfService,
                  ),
                ],
              ),
              const SettingsFooter(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _comingSoonRow(BuildContext context, IconData icon, String label) {
    return AppSettingsRow(
      icon: icon,
      title: label,
      showChevron: true,
      onTap: () => showComingSoon(context, label),
    );
  }
}
