internal import HealthKit
import Models

extension Array where Element == HKCorrelation {
  var groupedByMealId: [String: [HKCorrelation]] {
    Dictionary(grouping: self) {
      $0.metadata?[Metadata.mealId.rawValue] as? String ?? ""
    }
  }
}

extension Meal {
  init?(key: String, correlations: [HKCorrelation]) {
    guard
      let id = UUID(uuidString: key),
      let first = correlations.first,
      let name = first.metadata?[Metadata.mealName.rawValue] as? String else {
      return nil
    }
    self.init(
      id: id,
      name: name,
      date: first.startDate,
      mealItems: correlations.compactMap(MealItem.init(correlation:))
    )
  }
}

private extension MealItem {
  init?(correlation: HKCorrelation) {
    guard
      let metadata = correlation.metadata,
      let name = metadata[HKMetadataKeyFoodType] as? String,
      let idString = metadata[Metadata.mealItemId.rawValue] as? String,
      let id = UUID(uuidString: idString) else {
      return nil
    }
    self.init(
      id: id,
      name: name,
      macros: .init(correlation)
    )
  }
}

private extension Macros {
  init(_ correlation: HKCorrelation) {
    self.init(
      kcals: .init(correlation.get(.dietaryEnergyConsumed)),
      protein: .init(correlation.get(.dietaryProtein)),
      carbs: .init(correlation.get(.dietaryCarbohydrates)),
      fats: .init(correlation.get(.dietaryFatTotal))
    )
  }
}

private extension HKCorrelation {
  func get(_ id: HKQuantityTypeIdentifier) -> Int {
    objects
      .compactMap { $0 as? HKQuantitySample }
      .first {
        HKQuantityTypeIdentifier(rawValue: $0.quantityType.identifier) == id
      }?.quantity.doubleValue(for: id.unit) as? Int ?? 0
  }
}

