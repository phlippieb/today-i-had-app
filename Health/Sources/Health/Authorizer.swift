internal import HealthKit
internal import Overture

struct Authorization {
  var provider: AuthorizationProvider = HKHealthStore()
  
  func request() async throws(Health.Error) {
    try provider.verifyHealthDataAvailable()
    try await mapError(to: Health.Error.operationFailed) {
      try await provider.request(for: sampleTypes)
    }
  }
  
  /// The quantity types to request authorization for,
  /// Mapped -> [HKQuantityType] -> [HKSampleType]
  let sampleTypes: [HKSampleType] = [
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

protocol AuthorizationProvider {
  func verifyHealthDataAvailable() throws(Health.Error)
  func request(for sampleTypes: [HKSampleType]) async throws
}

extension HKHealthStore: AuthorizationProvider {
  func verifyHealthDataAvailable() throws(Error) {
    guard HKHealthStore.isHealthDataAvailable() else {
      throw .unavailable
    }
  }
  
  func request(for sampleTypes: [HKSampleType]) async throws {
    try await requestAuthorization(toShare: Set(sampleTypes), read: Set(sampleTypes))
  }
}
