import Models

public func totalDailyEnergyExpenditure(for measurements: BodyMeasurements) -> Calorie {
  .kcal(
    basalMetabolicRate(for: measurements).kcal * measurements.activityLevel.tdeeFactor
  )
}

extension ActivityLevel {
  var tdeeFactor: Double {
    switch self {
    case .sedentary: 1.2
    case .light: 1.375
    case .moderate: 1.55
    case .heavy: 1.725
    case .extreme: 1.9
    }
  }
}
