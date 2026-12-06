internal import HealthKit
import Models

struct Meals {
  var correlations: CorrelationsStore = HKHealthStore()
  
  func getAll() async throws(Health.Error) -> [Meal] {
    try await mapError(to: Health.Error.operationFailed) {
      try await correlations
        .get()
        .groupedByMealId
        .compactMap(Meal.init)
    }
  }
  
  func put(_ meal: Meal) async throws(Health.Error) {
    try await mapError(to: Health.Error.operationFailed) {
      try await correlations.put(
        meal.mealItems.map {
          HKCorrelation(meal: meal, mealItem: $0)
        }
      )
    }
  }
  
  func remove(_ meal: Meal) async throws(Health.Error) {
    try await mapError(to: Health.Error.operationFailed) {
      try await correlations.remove(with: meal.id)
    }
  }
}

protocol CorrelationsStore {
  func get(with mealId: UUID?) async throws -> [HKCorrelation]
  func put(_ correlations: [HKCorrelation]) async throws
  func remove(with mealId: UUID) async throws
}

extension CorrelationsStore {
  func get() async throws -> [HKCorrelation] {
    try await get(with: nil)
  }
}

// MARK: - Implementation on HKHealthStore

extension HKHealthStore: CorrelationsStore {
  func get(with mealId: UUID?) async throws -> [HKCorrelation] {
    try await HKSampleQueryDescriptor<HKCorrelation>
      .foodCorrelations()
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
