/// One plan price as the store reports it. MOCK strings in this phase.
class PlanPrice {
  /// Creates a price.
  const PlanPrice({
    required this.formattedPrice,
    this.formattedMonthlyEquivalent,
  });

  /// Localized price such as `$29.99`.
  final String formattedPrice;

  /// Optional monthly equivalent shown on the yearly card.
  final String? formattedMonthlyEquivalent;
}
