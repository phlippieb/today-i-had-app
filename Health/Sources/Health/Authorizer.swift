internal import HealthKit
internal import Overture

enum Authorization {
  static func request() async throws(Health.Error) {
    guard HKHealthStore.isHealthDataAvailable() else {
      throw .unavailable
    }
    try await mapError(to: Health.Error.operationFailed) {
      try await HKHealthStore().requestAuthorization(
        toShare: sampleTypes,
        read: sampleTypes
      )
    }
  }
  
  static let sampleTypes: Set<HKSampleType> = with(
    // The quantity types to request authorization for:
    [
      HKQuantityTypeIdentifier.height,
      .bodyMass,
      .dietaryEnergyConsumed,
      .dietaryProtein,
      .dietaryCarbohydrates,
      .dietaryFatTotal
    ],
    // Mapped -> [HKQuantityType] -> [HKSampleType] -> Set:
    pipe(
      { $0.compactMap(HKObjectType.quantityType(forIdentifier:)) },
      { $0.map { $0 as HKSampleType } },
      Set.init
    )
  )
}
