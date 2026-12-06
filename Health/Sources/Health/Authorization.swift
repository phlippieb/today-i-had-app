internal import HealthKit

protocol AuthorizationStore: Sendable {
  func verifyHealthDataAvailable() throws(Error)
  func request(for sampleTypes: [HKSampleType]) async throws
}

public struct Authorization: Sendable {
  let store: AuthorizationStore
  
  public func request() async throws(Error) {
    try store.verifyHealthDataAvailable()
    try await mapError(to: Error.operationFailed) {
      try await store.request(for: sampleTypes)
    }
  }
  
  /// The quantity types to request authorization for,
  /// Mapped -> [HKQuantityType] -> [HKSampleType]
  private let sampleTypes: [HKSampleType] = [
    HKQuantityTypeIdentifier.height,
    .bodyMass,
    .dietaryEnergyConsumed,
    .dietaryProtein,
    .dietaryCarbohydrates,
    .dietaryFatTotal
  ]
    .compactMap(HKObjectType.quantityType(forIdentifier:))
    .map { $0 as HKSampleType }
}
