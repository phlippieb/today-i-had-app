import HealthKit

final class HealthKitManager {
  enum Error: Swift.Error {
    case unavailable
  }
  
  private let healthStore = HKHealthStore()
  
  func requestAuthorization() async throws {
    guard HKHealthStore.isHealthDataAvailable() else {
      throw Error.unavailable
    }
    
    let typeIds: [HKQuantityTypeIdentifier] = [
      .height,
      .bodyMass,
      .dietaryEnergyConsumed,
      .dietaryProtein,
      .dietaryCarbohydrates,
      .dietaryFatTotal
    ]
    
    let requestTypes: Set<HKSampleType> = Set(typeIds.map {
      HKObjectType.quantityType(forIdentifier: $0)!
    })
    
    try await healthStore.requestAuthorization(toShare: requestTypes, read: requestTypes)
  }
  
  func getLatestHeight() async throws -> Double? {
    try await getLatestValue(for: .height, unit: .meter())
  }
  
  func setHeight(_ height: Meters) async throws {
    try await saveValue(height, for: .height, unit: .meter())
  }
  
  func getLatestWeight() async throws -> Double? {
    try await getLatestValue(for: .bodyMass, unit: .gramUnit(with: .kilo))
  }
  
  func setWeight(_ weight: Kilograms) async throws {
    try await saveValue(weight, for: .bodyMass, unit: .gramUnit(with: .kilo))
  }
}

private extension HealthKitManager {
  func getLatestValue(
    for identifier: HKQuantityTypeIdentifier,
    unit: HKUnit
  ) async throws -> Double? {
    guard let type = HKObjectType.quantityType(
      forIdentifier: identifier
    ) else {
      return nil
    }
    
    let descriptor = HKSampleQueryDescriptor<HKQuantitySample>(
      predicates: [.quantitySample(type: type)],
      sortDescriptors: [
        SortDescriptor(\.endDate, order: .reverse)
      ],
      limit: 1
    )
    
    let samples = try await descriptor.result(for: healthStore)
    
    return samples.first?.quantity.doubleValue(for: unit)
  }
  
  func saveValue(
    _ value: Double,
    for identifier: HKQuantityTypeIdentifier,
    unit: HKUnit
  ) async throws {
    guard let type = HKObjectType.quantityType(
      forIdentifier: identifier
    ) else { return }
    
    // Compare against the latest HealthKit value
    let existing = try await getLatestValue(
      for: identifier,
      unit: unit
    )
    guard existing != value else { return }
    
    let quantity = HKQuantity(unit: unit, doubleValue: value)
    
    let sample = HKQuantitySample(
      type: type,
      quantity: quantity,
      start: Date(),
      end: Date()
    )
    
    try await healthStore.save(sample)
  }
}

private extension Set<HKQuantityType> {
  static let nutritionTypes: Self = [
    .init(.dietaryEnergyConsumed),
    .init(.dietaryProtein),
    .init(.dietaryCarbohydrates),
    .init(.dietaryFatTotal)
  ]
}
