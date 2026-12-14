import '../domain/plan_price.dart';
import '../domain/premium_plan.dart';

/// Source of the three plan prices. The mock source is the only one now.
abstract interface class PlanPricesSource {
  /// Loads a price for every plan. Throws on failure.
  Future<Map<PremiumPlan, PlanPrice>> load();
}
