import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_button.dart';
import 'package:piccraft/features/premium/application/plan_prices_controller.dart';
import 'package:piccraft/features/premium/application/plan_prices_source.dart';
import 'package:piccraft/features/premium/domain/plan_price.dart';
import 'package:piccraft/features/premium/domain/premium_plan.dart';
import 'package:piccraft/features/premium/presentation/screens/premium_screen.dart';
import 'package:piccraft/features/premium/presentation/widgets/plan_price_skeleton.dart';
import 'package:piccraft/features/premium/presentation/widgets/plans_error_banner.dart';

import '../../support/settings_test_support.dart';

class _Controlled implements PlanPricesSource {
  final List<Completer<Map<PremiumPlan, PlanPrice>>> calls = [];

  @override
  Future<Map<PremiumPlan, PlanPrice>> load() {
    final completer = Completer<Map<PremiumPlan, PlanPrice>>();
    calls.add(completer);
    return completer.future;
  }
}

const _prices = {
  PremiumPlan.yearly: PlanPrice(
    formattedPrice: r'$29.99',
    formattedMonthlyEquivalent: r'$2.50',
  ),
  PremiumPlan.monthly: PlanPrice(formattedPrice: r'$4.99'),
  PremiumPlan.weekly: PlanPrice(formattedPrice: r'$1.99'),
};

const _plainPrices = {
  PremiumPlan.yearly: PlanPrice(formattedPrice: r'$29.99'),
  PremiumPlan.monthly: PlanPrice(formattedPrice: r'$4.99'),
  PremiumPlan.weekly: PlanPrice(formattedPrice: r'$1.99'),
};

Future<_Controlled> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1236, 4200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final source = _Controlled();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...settingsTestOverrides(),
        planPricesSourceProvider.overrideWithValue(source),
      ],
      child: MaterialApp(theme: buildLightTheme(), home: const PremiumScreen()),
    ),
  );
  await tester.pump();
  return source;
}

void main() {
  testWidgets('loading shows skeletons and a disabled CTA', (tester) async {
    await _pump(tester);
    expect(find.byType(PlanPriceSkeleton), findsNWidgets(3));
    final handle = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(RegExp(AppStrings.loadingPrice)),
      findsNWidgets(3),
    );
    handle.dispose();
    final cta = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Continue with PRO · Yearly'),
    );
    expect(cta.onPressed, isNull);
  });

  testWidgets('loaded shows prices, subtitles and an enabled CTA', (
    tester,
  ) async {
    final source = await _pump(tester);
    source.calls.single.complete(_prices);
    await tester.pumpAndSettle();

    expect(find.text(r'$29.99'), findsOneWidget);
    expect(find.text(r'$4.99'), findsOneWidget);
    expect(find.text(r'$1.99'), findsOneWidget);
    expect(find.text('per year'), findsOneWidget);
    expect(find.text('Every year · about \$2.50 / month'), findsOneWidget);
    expect(find.byType(PlanPriceSkeleton), findsNothing);

    await tester.tap(find.text('Continue with PRO · Yearly'));
    await tester.pump();
    expect(find.textContaining('coming soon'), findsOneWidget);
  });

  testWidgets('error shows the banner, Unavailable and a disabled CTA', (
    tester,
  ) async {
    final source = await _pump(tester);
    source.calls.single.completeError(Exception('offline'));
    await tester.pumpAndSettle();

    expect(find.byType(PlansErrorBanner), findsOneWidget);
    expect(find.text(AppStrings.plansErrorTitle), findsOneWidget);
    expect(find.text(AppStrings.priceUnavailable), findsNWidgets(3));
    final cta = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Continue with PRO · Yearly'),
    );
    expect(cta.onPressed, isNull);
  });

  testWidgets('Retry goes back to loading and then loaded', (tester) async {
    final source = await _pump(tester);
    source.calls.single.completeError(Exception('offline'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.retry));
    await tester.pump();
    expect(find.byType(PlanPriceSkeleton), findsNWidgets(3));

    source.calls.last.complete(_prices);
    await tester.pumpAndSettle();
    expect(find.text(r'$29.99'), findsOneWidget);
    expect(find.byType(PlansErrorBanner), findsNothing);
  });

  testWidgets('plan selection works in every state', (tester) async {
    final source = await _pump(tester);
    await tester.tap(find.text(AppStrings.planMonthly));
    await tester.pump();
    expect(find.text('Continue with PRO · Monthly'), findsOneWidget);

    source.calls.single.complete(_prices);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.planWeekly));
    await tester.pumpAndSettle();
    expect(find.text('Continue with PRO · Weekly'), findsOneWidget);
    expect(find.textContaining('Billed every 7 days'), findsOneWidget);
  });

  testWidgets('yearly falls back when the monthly equivalent is null', (
    tester,
  ) async {
    final source = await _pump(tester);
    source.calls.single.complete(_plainPrices);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.periodYearly), findsOneWidget);
  });
}
