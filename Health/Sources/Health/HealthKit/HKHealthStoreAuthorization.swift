internal import HealthKit

extension HKHealthStore: AuthorizationStore {
  func verifyHealthDataAvailable() throws(Error) {
    guard HKHealthStore.isHealthDataAvailable() else {
      throw .unavailable
    }
  }
  
  func request(toShare shareTypes: [HKSampleType], read readTypes: [HKObjectType]) async throws {
    try await requestAuthorization(toShare: Set(shareTypes), read: Set(readTypes))
  }
}

