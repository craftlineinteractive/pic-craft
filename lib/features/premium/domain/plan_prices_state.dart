import 'premium_plan.dart';
import 'plan_price.dart';

/// Loading status of the plan prices.
enum PlanPricesStatus {
  /// The request is running.
  loading,

  /// Prices are available.
  loaded,

  /// The request failed.
  error,
}

/// Prices of the three plans and their loading status.
class PlanPricesState {
  /// Creates the state.
  const PlanPricesState({
    required this.status,
    this.prices = const {},
    this.errorMessage,
  });

  /// Current status.
  final PlanPricesStatus status;

  /// Prices by plan. Empty unless [status] is loaded.
  final Map<PremiumPlan, PlanPrice> prices;

  /// Message shown in the error banner.
  final String? errorMessage;

  /// True when the prices are loaded.
  bool get isLoaded => status == PlanPricesStatus.loaded;

  /// True while the prices load.
  bool get isLoading => status == PlanPricesStatus.loading;

  /// Price of [plan], or null when it is not loaded yet.
  PlanPrice? priceOf(PremiumPlan plan) => prices[plan];
}
