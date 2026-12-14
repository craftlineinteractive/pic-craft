import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../data/mock/mock_plan_prices_source.dart';
import '../domain/plan_prices_state.dart';
import 'plan_prices_source.dart';

/// Price source of the Premium screen. Tests override this.
final planPricesSourceProvider = Provider<PlanPricesSource>(
  (ref) => const MockPlanPricesSource(),
);

/// Loads the plan prices once per app run and keeps the result.
class PlanPricesController extends Notifier<PlanPricesState> {
  @override
  PlanPricesState build() {
    Future<void>.microtask(load);
    return const PlanPricesState(status: PlanPricesStatus.loading);
  }

  /// Loads the prices and stores the result or the error.
  Future<void> load() async {
    state = const PlanPricesState(status: PlanPricesStatus.loading);
    try {
      final prices = await ref.read(planPricesSourceProvider).load();
      state = PlanPricesState(status: PlanPricesStatus.loaded, prices: prices);
    } catch (_) {
      state = const PlanPricesState(
        status: PlanPricesStatus.error,
        errorMessage: AppStrings.plansErrorBody,
      );
    }
  }

  /// Reloads after an error.
  Future<void> retry() => load();
}

/// The plan prices. Kept alive so a reopened screen needs no new load.
final planPricesControllerProvider =
    NotifierProvider<PlanPricesController, PlanPricesState>(
      PlanPricesController.new,
    );
