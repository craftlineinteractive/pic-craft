import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/premium/application/plan_prices_controller.dart';
import 'package:piccraft/features/premium/application/plan_prices_source.dart';
import 'package:piccraft/features/premium/domain/plan_price.dart';
import 'package:piccraft/features/premium/domain/plan_prices_state.dart';
import 'package:piccraft/features/premium/domain/premium_plan.dart';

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

ProviderContainer _container(PlanPricesSource source) {
  final container = ProviderContainer(
    overrides: [planPricesSourceProvider.overrideWithValue(source)],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('starts loading, then holds the loaded prices', () async {
    final source = _Controlled();
    final container = _container(source);
    expect(
      container.read(planPricesControllerProvider).status,
      PlanPricesStatus.loading,
    );
    await _flush();

    source.calls.single.complete(_prices);
    await _flush();
    final state = container.read(planPricesControllerProvider);
    expect(state.status, PlanPricesStatus.loaded);
    expect(state.priceOf(PremiumPlan.yearly)!.formattedPrice, r'$29.99');
  });

  test('a failure becomes the error state', () async {
    final source = _Controlled();
    final container = _container(source);
    container.read(planPricesControllerProvider);
    await _flush();
    source.calls.single.completeError(Exception('offline'));
    await _flush();
    final state = container.read(planPricesControllerProvider);
    expect(state.status, PlanPricesStatus.error);
    expect(state.errorMessage, isNotNull);
  });

  test('retry goes error to loading to loaded', () async {
    final source = _Controlled();
    final container = _container(source);
    container.read(planPricesControllerProvider);
    await _flush();
    source.calls.single.completeError(Exception('offline'));
    await _flush();

    final notifier = container.read(planPricesControllerProvider.notifier);
    final pending = notifier.retry();
    expect(
      container.read(planPricesControllerProvider).status,
      PlanPricesStatus.loading,
    );
    source.calls.last.complete(_prices);
    await pending;
    expect(
      container.read(planPricesControllerProvider).status,
      PlanPricesStatus.loaded,
    );
  });

  test('a second read reuses the cached result', () async {
    final source = _Controlled();
    final container = _container(source);
    container.read(planPricesControllerProvider);
    await _flush();
    source.calls.single.complete(_prices);
    await _flush();
    container.read(planPricesControllerProvider);
    container.read(planPricesControllerProvider);
    expect(source.calls.length, 1);
  });
}
