import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/state/theme_mode_provider.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/premium/application/plan_prices_controller.dart';
import 'package:piccraft/features/premium/application/plan_prices_source.dart';
import 'package:piccraft/features/premium/domain/plan_price.dart';
import 'package:piccraft/features/premium/domain/plan_prices_state.dart';
import 'package:piccraft/features/premium/domain/premium_plan.dart';
import 'package:piccraft/features/premium/presentation/screens/premium_screen.dart';
import 'package:piccraft/features/premium/presentation/widgets/plans_error_banner.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';

import 'test_overrides.dart';

/// Prices the fake source returns.
const prices = {
  PremiumPlan.yearly: PlanPrice(
    formattedPrice: r'$29.99',
    formattedMonthlyEquivalent: r'$2.50',
  ),
  PremiumPlan.monthly: PlanPrice(formattedPrice: r'$4.99'),
  PremiumPlan.weekly: PlanPrice(formattedPrice: r'$1.99'),
};

/// Source the test controls by hand.
class ControlledSource implements PlanPricesSource {
  /// Every pending request.
  final List<Completer<Map<PremiumPlan, PlanPrice>>> calls = [];

  @override
  Future<Map<PremiumPlan, PlanPrice>> load() {
    final completer = Completer<Map<PremiumPlan, PlanPrice>>();
    calls.add(completer);
    return completer.future;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late ControlledSource source;

  Future<void> start(WidgetTester tester) async {
    source = ControlledSource();
    container = ProviderContainer(
      overrides: [
        ...memorySettingsOverrides(),
        planPricesSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(container.dispose);
    tester.view.physicalSize = const Size(1440, 3120);
    tester.view.devicePixelRatio = 3.5;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.text(AppStrings.pro));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumScreen), findsOneWidget);
  }

  /// Holds a state on screen long enough for the host to capture it.
  Future<void> shot(WidgetTester tester, String name) async {
    // ignore: avoid_print
    print('PHASE:$name');
    await tester.pump(const Duration(seconds: 6));
  }

  Future<void> setMode(WidgetTester tester, {required bool dark}) async {
    container
        .read(settingsControllerProvider.notifier)
        .setThemeMode(
          settingsThemeModeFor(dark ? ThemeMode.dark : ThemeMode.light),
        );
    await tester.pumpAndSettle();
  }

  Future<void> setSmall(WidgetTester tester, {required bool small}) async {
    tester.view.physicalSize = small
        ? const Size(720, 1280)
        : const Size(1440, 3120);
    tester.view.devicePixelRatio = small ? 2 : 3.5;
    await tester.pumpAndSettle();
  }

  testWidgets('captures loading, loaded and error and retries', (tester) async {
    await start(tester);

    for (final small in [false, true]) {
      for (final dark in [false, true]) {
        await setSmall(tester, small: small);
        await setMode(tester, dark: dark);
        final size = small ? '360' : 'default';
        final mode = dark ? 'dark' : 'light';
        await shot(tester, 'b4.2_premium_loading_${mode}_$size');
      }
    }

    expect(
      container.read(planPricesControllerProvider).status,
      PlanPricesStatus.loading,
    );
    source.calls.single.complete(prices);
    await tester.pumpAndSettle();
    expect(
      container.read(planPricesControllerProvider).status,
      PlanPricesStatus.loaded,
    );

    for (final small in [false, true]) {
      for (final dark in [false, true]) {
        await setSmall(tester, small: small);
        await setMode(tester, dark: dark);
        final size = small ? '360' : 'default';
        final mode = dark ? 'dark' : 'light';
        await shot(tester, 'b4.2_premium_loaded_${mode}_$size');
      }
    }

    await setSmall(tester, small: false);
    await setMode(tester, dark: false);
    final retry = container.read(planPricesControllerProvider.notifier).retry();
    await tester.pump();
    source.calls.last.completeError(Exception('offline'));
    await retry;
    await tester.pumpAndSettle();
    expect(find.byType(PlansErrorBanner), findsOneWidget);

    for (final small in [false, true]) {
      for (final dark in [false, true]) {
        await setSmall(tester, small: small);
        await setMode(tester, dark: dark);
        final size = small ? '360' : 'default';
        final mode = dark ? 'dark' : 'light';
        expect(
          container.read(planPricesControllerProvider).status,
          PlanPricesStatus.error,
        );
        await shot(tester, 'b4.2_premium_error_${mode}_$size');
      }
    }

    await setSmall(tester, small: false);
    await setMode(tester, dark: false);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(AppStrings.retry));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.retry));
    await tester.pump();
    expect(
      container.read(planPricesControllerProvider).status,
      PlanPricesStatus.loading,
    );
    source.calls.last.complete(prices);
    await tester.pumpAndSettle();
    expect(find.text(r'$29.99'), findsOneWidget);
    expect(find.byType(PlansErrorBanner), findsNothing);
  });
}
