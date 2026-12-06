internal import HealthKit
import Foundation
import Models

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
    try await save(HKQuantitySample(identifier: identifier, value: value))
  }

  func getAge() throws -> Double {
    if let age = healthKitAge() {
      return age
    }
    if let stored = UserDefaults.standard.object(forKey: Self.ageKey) as? Double {
      return stored
    }
    if let stored = UserDefaults.standard.object(forKey: Self.ageKey) as? Int {
      return Double(stored)
    }
    throw Error.operationFailed
  }

  func setAge(_ value: Double) throws {
    // HealthKit date of birth is read-only; use UserDefaults only when HealthKit is unavailable.
    if healthKitAge() == nil {
      UserDefaults.standard.set(value, forKey: Self.ageKey)
    }
  }

  func getSex() throws -> Sex {
    if let mapped = healthKitSex() {
      return mapped
    }
    if let raw = UserDefaults.standard.string(forKey: Self.sexKey),
       let stored = Sex(rawValue: raw) {
      return stored
    }
    throw Error.operationFailed
  }

  func setSex(_ value: Sex) throws {
    // HealthKit biological sex is read-only; use UserDefaults only when HealthKit is unavailable.
    if healthKitSex() == nil {
      UserDefaults.standard.set(value.rawValue, forKey: Self.sexKey)
    }
  }

  private func healthKitAge() -> Double? {
    guard let components = try? dateOfBirthComponents(),
          let dob = Calendar.current.date(from: components),
          let age = Calendar.current.dateComponents([.year], from: dob, to: Date()).year else {
      return nil
    }
    return Double(age)
  }

  private func healthKitSex() -> Sex? {
    guard let biologicalSex = try? biologicalSex().biologicalSex else { return nil }
    return Sex(biologicalSex)
  }

  private static let ageKey = "bodyMeasurements.age"
  private static let sexKey = "bodyMeasurements.sex"
}

private extension Sex {
  init?(_ biologicalSex: HKBiologicalSex) {
    switch biologicalSex {
    case .male: self = .male
    case .female: self = .female
    case .other: self = .other
    default: return nil
    }
  }

  var rawValue: String {
    switch self {
    case .male: return "male"
    case .female: return "female"
    case .other: return "other"
    }
  }

  init?(rawValue: String) {
    switch rawValue {
    case "male": self = .male
    case "female": self = .female
    case "other": self = .other
    default: return nil
    }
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
