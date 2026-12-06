import Models

/// Mifflin-St Jeor equation
func basalMetabolicRate(for measurements: BodyMeasurements) -> Double {
  (measurements.weight.rawValue * 10)
  + (measurements.height.rawValue * 62.5)
  - Double(measurements.age * 5)
  + measurements.sex.bmrAdjustment
}

private extension Sex {
  var bmrAdjustment: Double {
    switch self {
    case .male: +5
    case .female: -161
    case .other: 0
    }
  }
}
