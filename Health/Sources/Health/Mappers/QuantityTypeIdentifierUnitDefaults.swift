internal import HealthKit

extension HKQuantityTypeIdentifier {
  /// Standardised default unit to use for supported quanity type identifiers
  var unit: HKUnit {
    switch self {
    case .height:
        .meter()
      
    case .bodyMass:
        .gramUnit(with: .kilo)
      
    case .dietaryEnergyConsumed:
        .kilocalorie()
      
    case .dietaryProtein,
        .dietaryCarbohydrates,
        .dietaryFatTotal:
        .gram()
      
    default:
      fatalError()
    }
  }
}
