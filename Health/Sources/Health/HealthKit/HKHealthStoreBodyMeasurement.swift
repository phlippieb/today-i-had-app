internal import HealthKit

extension HKHealthStore: BodyMeasurementStore {
  func get(_ identifier: HKQuantityTypeIdentifier) async throws -> Double {
    let descriptor = HKSampleQueryDescriptor<HKQuantitySample>.type(identifier)
    guard let result = try await mapError(to: Error.operationFailed, {
      try await descriptor.result(for: self)
    }).first else {
      throw Error.operationFailed
    }
    return result.quantity.doubleValue(for: identifier.unit)
  }
  
  func set(_ identifier: HKQuantityTypeIdentifier, to value: Double) async throws {
    try await HKHealthStore().save(HKQuantitySample(identifier: identifier, value: value))
  }
}

private extension HKSampleQueryDescriptor<HKQuantitySample> {
  static func type(_ id: HKQuantityTypeIdentifier) -> Self {
    .init(
      predicates: [
        .quantitySample(
          type: HKObjectType.quantityType(forIdentifier: id)!
        )
      ],
      sortDescriptors: [
        SortDescriptor(\.endDate, order: .reverse)
      ],
      limit: 1
    )
  }
}

private extension HKQuantitySample {
  convenience init(identifier: HKQuantityTypeIdentifier, value: Double, date: Date = Date()) {
    self.init(
      type: HKObjectType.quantityType(forIdentifier: identifier)!,
      quantity: HKQuantity(unit: identifier.unit, doubleValue: value),
      start: date,
      end: date
    )
  }
}
