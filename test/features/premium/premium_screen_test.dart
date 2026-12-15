import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';
import 'package:piccraft/features/premium/application/plan_prices_controller.dart';
import 'package:piccraft/features/premium/data/mock/mock_plan_prices_source.dart';
import 'package:piccraft/features/premium/presentation/screens/premium_screen.dart';

import '../../support/settings_test_support.dart';

const _fastSource = MockPlanPricesSource(delay: Duration.zero);

Widget _harness() {
  return ProviderScope(
    overrides: [
      ...settingsTestOverrides(),
      planPricesSourceProvider.overrideWithValue(_fastSource),
    ],
    child: MaterialApp(theme: buildLightTheme(), home: const PremiumScreen()),
  );
}

Future<void> _setTallPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1236, 4200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('shows the intro, eight benefits and the yearly CTA', (
    tester,
  ) async {
    await _setTallPhone(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.premiumIntro), findsOneWidget);
    expect(find.text('Unlimited Image Processing'), findsOneWidget);
    expect(find.text('Advanced Compression'), findsOneWidget);
    expect(find.text('Bulk Processing'), findsOneWidget);
    expect(find.text('Advanced Editing Tools'), findsOneWidget);
    expect(find.text('Background Tools'), findsOneWidget);
    expect(find.text('Premium Filters & Effects'), findsOneWidget);
    expect(find.text('No Advertisements'), findsOneWidget);
    expect(find.text('Advanced Export Controls'), findsOneWidget);
    expect(find.text('Continue with PRO · Yearly'), findsOneWidget);
    expect(find.textContaining('Billed every year'), findsOneWidget);
  });

  testWidgets('choosing Monthly and Weekly updates CTA and disclosure', (
    tester,
  ) async {
    await _setTallPhone(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.planMonthly));
    await tester.pumpAndSettle();
    expect(find.text('Continue with PRO · Monthly'), findsOneWidget);
    expect(find.textContaining('Billed every month'), findsOneWidget);

    await tester.tap(find.text(AppStrings.planWeekly));
    await tester.pumpAndSettle();
    expect(find.text('Continue with PRO · Weekly'), findsOneWidget);
    expect(find.textContaining('Billed every 7 days'), findsOneWidget);
  });

  testWidgets('back from a pushed Premium returns to Home', (tester) async {
    await _setTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...settingsTestOverrides(),
          planPricesSourceProvider.overrideWithValue(_fastSource),
        ],
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.pro));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumScreen), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
