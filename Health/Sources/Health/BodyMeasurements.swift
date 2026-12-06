internal import HealthKit
import Models

struct BodyMeasurements {
  var store: BodyMeasurementStore = HKHealthStore()
  
  func getHeight() async throws(Health.Error) -> Meters {
    try await mapError(to: Health.Error.operationFailed) {
      .init(try await store.get(.height))
    }
  }
  
  func setHeight(_ value: Meters) async throws(Health.Error) {
    try await mapError(to: Health.Error.operationFailed) {
      try await store.set(.height, to: value.rawValue)
    }
  }
  
  func getBodyMass() async throws(Health.Error) -> Kilograms {
    try await mapError(to: Health.Error.operationFailed) {
      .init(try await store.get(.bodyMass))
    }
  }
  
  func setBodyMass(_ value: Kilograms) async throws(Health.Error) {
    try await mapError(to: Health.Error.operationFailed) {
      try await store.set(.bodyMass, to: value.rawValue)
    }
  }
}

protocol BodyMeasurementStore {
  func get(_ identifier: HKQuantityTypeIdentifier) async throws -> Double
  func set(_ identifier: HKQuantityTypeIdentifier, to value: Double) async throws
}

extension HKHealthStore: BodyMeasurementStore {
  func get(_ identifier: HKQuantityTypeIdentifier) async throws -> Double {
    let descriptor = HKSampleQueryDescriptor<HKQuantitySample>.type(identifier)
    guard let result = try await mapError(to: Health.Error.operationFailed, {
      try await descriptor.result(for: self)
    }).first else {
      throw Health.Error.operationFailed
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
