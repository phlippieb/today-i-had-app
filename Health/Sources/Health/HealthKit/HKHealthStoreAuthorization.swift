internal import HealthKit

extension HKHealthStore: AuthorizationStore {
  func verifyHealthDataAvailable() throws(Error) {
    guard HKHealthStore.isHealthDataAvailable() else {
      throw .unavailable
    }
  }
  
  func request(for sampleTypes: [HKSampleType]) async throws {
    try await requestAuthorization(toShare: Set(sampleTypes), read: Set(sampleTypes))
  }
}

