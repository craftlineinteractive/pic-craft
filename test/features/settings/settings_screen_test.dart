import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/features/premium/application/plan_prices_controller.dart';
import 'package:piccraft/features/premium/data/mock/mock_plan_prices_source.dart';
import 'package:piccraft/app/state/theme_mode_provider.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/premium/presentation/screens/premium_screen.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/presentation/screens/settings_screen.dart';

Widget _harness({ProviderContainer? container}) {
  final app = MaterialApp(
    theme: buildLightTheme(),
    home: const Scaffold(body: SettingsScreen()),
  );
  if (container == null) {
    return ProviderScope(child: app);
  }
  return UncontrolledProviderScope(container: container, child: app);
}

Future<void> _setPhoneSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1236, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('renders the premium card and every section', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.proTitle), findsOneWidget);
    expect(find.text(AppStrings.managePremium), findsOneWidget);
    expect(find.text(AppStrings.appearance), findsOneWidget);
    expect(find.text(AppStrings.theme), findsOneWidget);
    expect(find.text(AppStrings.language), findsOneWidget);
    expect(find.text(AppStrings.processing), findsOneWidget);
    expect(find.text(AppStrings.defaultImageQuality), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text(AppStrings.saveLocation), findsOneWidget);
    expect(find.text('Pictures/PicCraft'), findsOneWidget);
  });

  testWidgets('toggling Remove GPS updates the value', (tester) async {
    await _setPhoneSize(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(_harness(container: container));
    await tester.pumpAndSettle();
    expect(container.read(settingsControllerProvider).removeGps, isFalse);

    await tester.tap(find.text(AppStrings.removeGps));
    await tester.pumpAndSettle();

    expect(container.read(settingsControllerProvider).removeGps, isTrue);
  });

  testWidgets('theme sheet applies Dark immediately', (tester) async {
    await _setPhoneSize(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(_harness(container: container));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.theme));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.dark));
    await tester.pumpAndSettle();

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(find.text(AppStrings.dark), findsOneWidget);
  });

  testWidgets('theme sheet works inside the router shell', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        planPricesSourceProvider.overrideWithValue(
          const MockPlanPricesSource(delay: Duration.zero),
        ),
      ],
      child: const PicCraftApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.theme));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.dark));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text(AppStrings.dark), findsOneWidget);
  });

  testWidgets('Manage Premium opens the Premium screen', (tester) async {
    await _setPhoneSize(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        planPricesSourceProvider.overrideWithValue(
          const MockPlanPricesSource(delay: Duration.zero),
        ),
      ],
      child: const PicCraftApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.managePremium));
    await tester.pumpAndSettle();

    expect(find.byType(PremiumScreen), findsOneWidget);
  });
}
