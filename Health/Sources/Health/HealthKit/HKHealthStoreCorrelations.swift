internal import HealthKit

extension HKHealthStore: CorrelationsStore {
  func get(with mealId: UUID?) async throws -> [HKCorrelation] {
    try await HKSampleQueryDescriptor<HKCorrelation>
      .foodCorrelations(mealId: mealId)
      .result(for: self)
  }
  
  func put(_ correlations: [HKCorrelation]) async throws {
    try await save(correlations)
  }
  
  func remove(with mealId: UUID) async throws {
    try await deleteObjects(
      of: HKCorrelationType.correlationType(forIdentifier: .food)!,
      predicate: mealIdPredicate(mealId))
  }
}

private extension HKSampleQueryDescriptor<HKCorrelation> {
  /// - Parameter mealId: if nil, all food correlations are returned
  static func foodCorrelations(mealId: UUID? = nil) -> Self {
    .init(
      predicates: [
        .correlation(
          type: .correlationType(forIdentifier: .food)!,
          predicate: mealId.map(mealIdPredicate)
        )
      ],
      sortDescriptors: [
        SortDescriptor(\.startDate, order: .reverse)
      ],
      limit: HKObjectQueryNoLimit
    )
  }
  
}

private func mealIdPredicate(_ mealId: UUID) -> NSPredicate {
  HKQuery.predicateForObjects(
    withMetadataKey: Metadata.mealId.rawValue,
    allowedValues: [mealId.uuidString]
  )
}

