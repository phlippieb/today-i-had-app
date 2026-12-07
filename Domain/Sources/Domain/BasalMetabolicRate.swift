import Models

/// Mifflin-St Jeor equation
public func basalMetabolicRate(for measurements: BodyMeasurements) -> Calorie {
  .kcal(
    (measurements.weight.kilogram * 10)
  + (measurements.height.meter * 625) // 6.25 * height in cm
  - Double(measurements.age * 5)
  + measurements.sex.bmrAdjustment
  )
}

private extension Sex {
  var bmrAdjustment: Double {
    switch self {
    case .male: +5
    case .female: -161
    // Midpoint of the male and female constants; a documented placeholder.
    case .other: -78
    }
  }
}
