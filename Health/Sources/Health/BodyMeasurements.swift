internal import HealthKit

enum BodyMeasurements {
  static func getHeightM() async throws(Health.Error) -> Double {
    try await get(.height, .meter())
  }
  
  static func setHeight(m: Double) async throws(Health.Error) {
    try await set(m, .height, .meter())
  }
  
  static func getBodyMassKg() async throws(Health.Error) -> Double {
    try await get(.bodyMass, .gramUnit(with: .kilo))
  }
  
  static func setBodyMass(kg: Double) async throws(Health.Error) {
    try await set(kg, .bodyMass, .gramUnit(with: .kilo))
  }
}

// MARK: - Get/Set

extension BodyMeasurements {
  static func get(
    _ identifier: HKQuantityTypeIdentifier,
    _ unit: HKUnit
  ) async throws(Health.Error) -> Double {
    let descriptor = HKSampleQueryDescriptor<HKQuantitySample>(
      predicates: [
        .quantitySample(
          type: HKObjectType.quantityType(forIdentifier: identifier)!
        )
      ],
      sortDescriptors: [
        SortDescriptor(\.endDate, order: .reverse)
      ],
      limit: 1
    )
    guard let result = try await mapError(to: Health.Error.operationFailed, {
      try await descriptor.result(for: HKHealthStore())
    }).first else {
      throw .operationFailed
    }
    return result.quantity.doubleValue(for: unit)
  }
  
  static func set(
    _ value: Double,
    _ identifier: HKQuantityTypeIdentifier,
    _ unit: HKUnit
  ) async throws(Health.Error) {
    guard value != (try await get(identifier, unit)) else { return }
    
    try await mapError(to: Health.Error.operationFailed) {
      try await HKHealthStore().save(
        HKQuantitySample(
          type: HKObjectType.quantityType(forIdentifier: identifier)!,
          quantity: HKQuantity(unit: unit, doubleValue: value),
          start: Date(),
          end: Date()
        )
      )
    }
  }
}
