import Models

public func totalDailyEnergyExpenditure(for measurements: BodyMeasurements) -> Calorie {
  .kcal(
    basalMetabolicRate(for: measurements).kcal * measurements.activityLevel.tdeeFactor
  )
}

extension ActivityLevel {
  // TODO: Consider adding all
  /// Sedentary (little or no exercise): BMR × 1.2
  /// Lightly active (exercise 1-3 days per week): BMR × 1.375
  /// Moderately active (exercise 3-5 days per week): BMR × 1.55
  /// Very active (exercise 6-7 days per week): BMR × 1.725
  /// Extremely active (intense daily training or physical job): BMR × 1.9
  var tdeeFactor: Double {
    switch self {
    case .light: 1.375
    case .moderate: 1.55
    case .heavy: 1.725
    }
  }
}
