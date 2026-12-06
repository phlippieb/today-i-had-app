internal import HealthKit
import Models

protocol BodyMeasurementStore: Sendable {
  func get(_ identifier: HKQuantityTypeIdentifier) async throws -> Double
  func set(_ identifier: HKQuantityTypeIdentifier, to value: Double) async throws
}

public struct BodyMeasurements: Sendable {
  let store: BodyMeasurementStore
  
  public func getHeight() async throws(Error) -> Height {
    try await mapError(to: Error.operationFailed) {
      .meter(try await store.get(.height))
    }
  }
  
  public func setHeight(_ value: Height) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try await store.set(.height, to: value.meter)
    }
  }
  
  public func getBodyMass() async throws(Error) -> Weight {
    try await mapError(to: Error.operationFailed) {
      .kilogram(try await store.get(.bodyMass))
    }
  }
  
  public func setBodyMass(_ value: Weight) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try await store.set(.bodyMass, to: value.kilogram)
    }
  }
}
