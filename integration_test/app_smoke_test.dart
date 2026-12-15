import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/history/presentation/screens/history_screen.dart';
import 'package:piccraft/features/history/presentation/widgets/history_filter_tabs.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';
import 'package:piccraft/features/premium/presentation/screens/premium_screen.dart';
import 'package:piccraft/features/settings/presentation/screens/settings_screen.dart';

import 'test_overrides.dart';

/// B1 flows on a real device: navigation, filters, sort, clear, switches,
/// sheets and plan selection.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: memorySettingsOverrides(),
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
  }

  Future<void> tapIcon(WidgetTester tester, IconData icon) async {
    await tester.tap(find.byIcon(icon).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
  }

  Future<void> openHistoryOptions(WidgetTester tester) async {
    await tester.tap(find.byIcon(AppIcons.moreVertical).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
  }

  /// Drags a list to its top so rows above the fold are built again.
  Future<void> scrollToTop(WidgetTester tester) async {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  Brightness brightnessOf(WidgetTester tester, Type screen) =>
      Theme.of(tester.element(find.byType(screen))).brightness;

  testWidgets('View All opens the History tab', (tester) async {
    await start(tester);
    await tapText(tester, AppStrings.viewAll);
    expect(find.byType(HistoryScreen), findsOneWidget);
  });

  testWidgets('every History filter can be selected', (tester) async {
    await start(tester);
    await tapIcon(tester, AppIcons.history);
    for (final label in [
      AppStrings.filterEdited,
      AppStrings.filterExported,
      AppStrings.filterFavorites,
      AppStrings.filterAll,
    ]) {
      final chip = find.descendant(
        of: find.byType(HistoryFilterTabs),
        matching: find.text(label),
      );
      await tester.tap(chip);
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
    }
    expect(find.text('mountain_landscape.jpg'), findsOneWidget);
  });

  testWidgets('sort Oldest then Newest runs through the options sheet', (
    tester,
  ) async {
    await start(tester);
    await tapIcon(tester, AppIcons.history);

    await openHistoryOptions(tester);
    await tapText(tester, AppStrings.sortByOldest);
    expect(find.byType(HistoryScreen), findsOneWidget);

    await openHistoryOptions(tester);
    await tapText(tester, AppStrings.sortByNewest);
    expect(find.byType(HistoryScreen), findsOneWidget);
  });

  testWidgets('Clear History empties History and Home recents', (tester) async {
    await start(tester);
    await tapIcon(tester, AppIcons.history);

    await openHistoryOptions(tester);
    await tapText(tester, AppStrings.clearHistory);
    await tapText(tester, AppStrings.clear);

    expect(find.text(AppStrings.noHistory), findsOneWidget);

    await tapIcon(tester, AppIcons.home);
    expect(find.text(AppStrings.noRecentImages), findsOneWidget);
  });

  testWidgets('each Settings switch flips', (tester) async {
    await start(tester);
    await tapIcon(tester, AppIcons.settings);

    for (final title in [
      AppStrings.preserveMetadata,
      AppStrings.removeGps,
      AppStrings.confirmOverwrite,
      AppStrings.hapticFeedback,
      AppStrings.keepScreenAwake,
    ]) {
      final before = tester
          .widgetList<Switch>(find.byType(Switch))
          .where((widget) => widget.value)
          .toList();
      await tapText(tester, title);
      final after = tester
          .widgetList<Switch>(find.byType(Switch))
          .where((widget) => widget.value)
          .toList();
      expect(after.length, isNot(before.length), reason: '$title did not flip');
    }
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('theme sheet applies Dark then Light', (tester) async {
    await start(tester);
    await tapIcon(tester, AppIcons.settings);
    expect(brightnessOf(tester, SettingsScreen), Brightness.light);

    await tapText(tester, AppStrings.theme);
    await tapText(tester, AppStrings.dark);
    expect(brightnessOf(tester, SettingsScreen), Brightness.dark);

    await tapText(tester, AppStrings.theme);
    await tapText(tester, AppStrings.light);
    expect(brightnessOf(tester, SettingsScreen), Brightness.light);
  });

  testWidgets('quality sheet changes the row value', (tester) async {
    await start(tester);
    await tapIcon(tester, AppIcons.settings);
    expect(find.text('90%'), findsOneWidget);

    await tapText(tester, AppStrings.defaultImageQuality);
    await tester.drag(find.byType(Slider), const Offset(-120, 0));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    await tester.tapAt(const Offset(20, 30));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(find.text('90%'), findsNothing);
    expect(find.textContaining('%'), findsOneWidget);
  });

  testWidgets('format and language sheets select and close', (tester) async {
    await start(tester);
    await tapIcon(tester, AppIcons.settings);

    await tapText(tester, AppStrings.defaultExportFormat);
    await tapText(tester, AppStrings.formatPng);
    expect(find.text(AppStrings.formatPng), findsOneWidget);

    await scrollToTop(tester);
    await tapText(tester, AppStrings.language);
    await tapText(tester, AppStrings.english);
    expect(find.text(AppStrings.languageSheetNote), findsNothing);
  });

  testWidgets('Android back returns from History and Settings', (tester) async {
    await start(tester);
    await tapIcon(tester, AppIcons.history);
    await goBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tapIcon(tester, AppIcons.settings);
    await goBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Premium plan selection then back', (tester) async {
    await start(tester);
    await tapText(tester, AppStrings.pro);
    expect(find.byType(PremiumScreen), findsOneWidget);

    await tapText(tester, AppStrings.planMonthly);
    expect(find.textContaining(AppStrings.continueWithPro), findsOneWidget);

    await tapIcon(tester, AppIcons.arrowLeft);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
