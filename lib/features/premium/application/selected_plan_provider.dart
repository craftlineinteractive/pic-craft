import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/premium_plan.dart';

/// Holds the plan the user picked. Yearly is the default.
class SelectedPlanController extends Notifier<PremiumPlan> {
  @override
  PremiumPlan build() => PremiumPlan.yearly;

  /// Selects a plan.
  void select(PremiumPlan plan) => state = plan;
}

/// The selected premium plan.
final selectedPlanProvider =
    NotifierProvider<SelectedPlanController, PremiumPlan>(
      SelectedPlanController.new,
    );
