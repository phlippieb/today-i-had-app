internal import HealthKit
import Models

protocol BodyMeasurementStore: Sendable {
  func get(_ identifier: HKQuantityTypeIdentifier) async throws -> Double
  func set(_ identifier: HKQuantityTypeIdentifier, to value: Double) async throws
}

public struct BodyMeasurements: Sendable {
  let store: BodyMeasurementStore
  
  public func getHeight() async throws(Error) -> Meters {
    try await mapError(to: Error.operationFailed) {
      .init(try await store.get(.height))
    }
  }
  
  public func setHeight(_ value: Meters) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try await store.set(.height, to: value.rawValue)
    }
  }
  
  public func getBodyMass() async throws(Error) -> Kilograms {
    try await mapError(to: Error.operationFailed) {
      .init(try await store.get(.bodyMass))
    }
  }
  
  public func setBodyMass(_ value: Kilograms) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try await store.set(.bodyMass, to: value.rawValue)
    }
  }
}
