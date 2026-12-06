internal import HealthKit
internal import Overture
import Models

extension HKCorrelation {
  convenience init(meal: Meal, mealItem: MealItem) {
    self.init(
      type: .correlationType(forIdentifier: .food)!,
      start: meal.date,
      end: meal.date,
      objects: Set(
        mealItem.macros.sampleValues.map { id, value in
          HKQuantitySample(id: id, value: Double(value), date: meal.date)
        }
      ),
      metadata: [
        HKMetadataKeyFoodType: mealItem.name,
        Metadata.mealItemId.rawValue: mealItem.id.uuidString,
        Metadata.mealId.rawValue: meal.id.uuidString,
        Metadata.mealName.rawValue: meal.name
      ]
    )
  }
}

private extension Macros {
  var sampleValues: [HKQuantityTypeIdentifier: Double] {
    [
      .dietaryEnergyConsumed: calories.kcal,
      .dietaryProtein: proteins.gram,
      .dietaryCarbohydrates: carbs.gram,
      .dietaryFatTotal: fats.gram
    ]
  }
}

private extension HKQuantitySample {
  convenience init(
    id: HKQuantityTypeIdentifier,
    value: Double,
    date: Date
  ) {
    self.init(
      type: .quantityType(forIdentifier: id)!,
      quantity: .init(unit: id.unit, doubleValue: value),
      start: date,
      end: date
    )
  }
}

