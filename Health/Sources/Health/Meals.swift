internal import HealthKit
import Models

protocol CorrelationsStore: Sendable {
  func get(with mealId: UUID?) async throws -> [HKCorrelation]
  func put(_ correlations: [HKCorrelation]) async throws
  func remove(with mealId: UUID) async throws
}

extension CorrelationsStore {
  func get() async throws -> [HKCorrelation] {
    try await get(with: nil)
  }
}

public struct Meals: Sendable {
  let store: CorrelationsStore
  
  public func getAll() async throws(Error) -> [Meal] {
    try await mapError(to: Error.operationFailed) {
      try await store
        .get()
        .groupedByMealId
        .compactMap(Meal.init)
    }
  }
  
  public func put(_ meal: Meal) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try await store.put(
        meal.mealItems.map {
          HKCorrelation(meal: meal, mealItem: $0)
        }
      )
    }
  }
  
  public func remove(_ meal: Meal) async throws(Error) {
    try await mapError(to: Error.operationFailed) {
      try await store.remove(with: meal.id)
    }
  }
}
