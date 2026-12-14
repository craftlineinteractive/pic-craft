import '../../../../core/constants/app_strings.dart';
import '../../domain/plan_price.dart';
import '../../domain/premium_plan.dart';
import '../../application/plan_prices_source.dart';

/// MOCK prices. The only place with price strings until billing arrives.
class MockPlanPricesSource implements PlanPricesSource {
  /// Creates the mock source with an optional [delay].
  const MockPlanPricesSource({this.delay = const Duration(milliseconds: 600)});

  /// Simulated network delay.
  final Duration delay;

  @override
  Future<Map<PremiumPlan, PlanPrice>> load() async {
    await Future<void>.delayed(delay);
    return const {
      PremiumPlan.yearly: PlanPrice(
        formattedPrice: r'$29.99',
        formattedMonthlyEquivalent: r'$2.50',
      ),
      PremiumPlan.monthly: PlanPrice(formattedPrice: r'$4.99'),
      PremiumPlan.weekly: PlanPrice(formattedPrice: r'$1.99'),
    };
  }
}

/// Error text of the mock failure used by tests.
const String mockPlansError = AppStrings.plansErrorBody;
