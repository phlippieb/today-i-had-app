import Models

public func totalDailyEnergyExpenditure(for measurements: BodyMeasurements) -> Calorie {
  .kcal(
    basalMetabolicRate(for: measurements).kcal * measurements.activityLevel.tdeeFactor
  )
}

extension ActivityLevel {
  var tdeeFactor: Double {
    switch self {
    case .sedentary: 1.4
    case .light: 1.55
    case .moderate: 1.7
    case .heavy: 1.9
    case .extreme: 2.1
    }
  }
}
