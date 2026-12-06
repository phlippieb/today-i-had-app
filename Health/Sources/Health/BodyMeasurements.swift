internal import HealthKit
import Models

protocol BodyMeasurementStore: Sendable {
  func get(_ identifier: HKQuantityTypeIdentifier) async throws -> Double
  func set(_ identifier: HKQuantityTypeIdentifier, to value: Double) async throws
  func getAge() throws -> Double
  func setAge(_ value: Double) throws
  func getSex() throws -> Sex
  func setSex(_ value: Sex) throws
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

  public func getAge() async throws(Error) -> Double {
    try await mapError(to: Error.operationFailed) {
      try store.getAge()
    }
  }

  public func setAge(_ value: Double) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try store.setAge(value)
    }
  }

  public func getSex() async throws(Error) -> Sex {
    try await mapError(to: Error.operationFailed) {
      try store.getSex()
    }
  }

  public func setSex(_ value: Sex) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try store.setSex(value)
    }
  }
}
