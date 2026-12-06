internal import HealthKit

protocol AuthorizationStore: Sendable {
  func verifyHealthDataAvailable() throws(Error)
  func request(toShare shareTypes: [HKSampleType], read readTypes: [HKObjectType]) async throws
}

public struct Authorization: Sendable {
  let store: AuthorizationStore
  
  public func request() async throws(Error) {
    try store.verifyHealthDataAvailable()
    try await mapError(to: Error.operationFailed) {
      try await store.request(toShare: shareTypes, read: readTypes)
    }
  }
  
  /// The quantity types to request authorization for.
  private let shareTypes: [HKSampleType] = [
    HKQuantityTypeIdentifier.height,
    .bodyMass,
    .dietaryEnergyConsumed,
    .dietaryProtein,
    .dietaryCarbohydrates,
    .dietaryFatTotal
  ]
    .compactMap(HKObjectType.quantityType(forIdentifier:))
    .map { $0 as HKSampleType }

  private let readTypes: [HKObjectType] = {
    var types: [HKObjectType] = [
      HKQuantityTypeIdentifier.height,
      .bodyMass,
      .dietaryEnergyConsumed,
      .dietaryProtein,
      .dietaryCarbohydrates,
      .dietaryFatTotal
    ]
      .compactMap(HKObjectType.quantityType(forIdentifier:))
      .map { $0 as HKObjectType }

    if let dob = HKObjectType.characteristicType(forIdentifier: .dateOfBirth) {
      types.append(dob)
    }
    if let sex = HKObjectType.characteristicType(forIdentifier: .biologicalSex) {
      types.append(sex)
    }
    return types
  }()
}
