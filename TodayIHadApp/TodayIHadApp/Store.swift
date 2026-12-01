import Observation
import SwiftUI

@Observable class Store {
  var bodyMeasurements = BodyMeasurements(
    height: 1.7,
    weight: 70,
    activityLevel: .light
  )
  
  var targetMacros: TargetMacros = .init(
    lowerBound: .unit,
    upperBound: .unit
  )
  
  var meals: [Meal]
  
  init(meals: [Meal] = []) {
    self.meals = meals
  }
}

// MARK: - Manage body measurements

extension Store {
  func loadBodyMeasurements(_ manager: HealthKitManager) async throws {
    if let activityLevel = UserDefaultsManager().get(.activityLevel) {
      bodyMeasurements.activityLevel = activityLevel
    }
    if let height = try await manager.getLatestHeight() {
      bodyMeasurements.height = height
    }
    if let weight = try await manager.getLatestWeight() {
      bodyMeasurements.weight = weight
    }
  }
  
  func save(
    _ bodyMeasurements: BodyMeasurements,
    manager: HealthKitManager
  ) async throws {
    // Update local values
    self.bodyMeasurements = bodyMeasurements
    
    UserDefaultsManager().set(.activityLevel, value: bodyMeasurements.activityLevel)
    
    // Manager only writes if the value is different from the latest stored.
    try await manager.setHeight(bodyMeasurements.height)
    try await manager.setWeight(bodyMeasurements.weight)
  }
}

// MARK: - Manage target macros state

extension Store {
  func save(_ targetMacros: TargetMacros) {
    // Update local values
    self.targetMacros = targetMacros
    
    // Save to UserDefaults
    let defaults = UserDefaultsManager()
    defaults.set(.caloriesTargetMin, value: targetMacros.lowerBound.kcals)
    defaults.set(.caloriesTargetMax, value: targetMacros.upperBound.kcals)
    defaults.set(.proteinsTargetMin, value: targetMacros.lowerBound.protein)
    defaults.set(.proteinsTargetMax, value: targetMacros.upperBound.protein)
    defaults.set(.carbsTargetMin, value: targetMacros.lowerBound.carbs)
    defaults.set(.carbsTargetMax, value: targetMacros.upperBound.carbs)
    defaults.set(.fatsTargetMin, value: targetMacros.lowerBound.fats)
    defaults.set(.fatsTargetMax, value: targetMacros.upperBound.fats)
  }
  
  func loadTargetMacros() {
    let defaults = UserDefaultsManager()
    let suggested = bodyMeasurements.suggestedTargetMacros
    self.targetMacros.lowerBound.kcals = defaults.get(.caloriesTargetMin).nonZero ?? suggested.lowerBound.kcals
    self.targetMacros.upperBound.kcals = defaults.get(.caloriesTargetMax).nonZero ?? suggested.upperBound.kcals
    self.targetMacros.lowerBound.protein = defaults.get(.proteinsTargetMin).nonZero ?? suggested.lowerBound.protein
    self.targetMacros.upperBound.protein = defaults.get(.proteinsTargetMax).nonZero ?? suggested.upperBound.protein
    self.targetMacros.lowerBound.carbs = defaults.get(.carbsTargetMin).nonZero ?? suggested.lowerBound.carbs
    self.targetMacros.upperBound.carbs = defaults.get(.carbsTargetMax).nonZero ?? suggested.upperBound.carbs
    self.targetMacros.lowerBound.fats = defaults.get(.fatsTargetMin).nonZero ?? suggested.lowerBound.fats
    self.targetMacros.upperBound.fats = defaults.get(.fatsTargetMax).nonZero ?? suggested.upperBound.fats
  }
}

private extension Int {
  var nonZero: Int? {
    self == 0 ? nil : self
  }
}

// MARK: - Manage Meals state

extension Store {
  func loadMeals(manager: HealthKitManager) async throws {
    let meals = try await manager.getMeals()
    self.meals = meals
  }
  
  func save(_ meal: Meal, manager: HealthKitManager) {
    if let index = meals.indexOf(meal) {
      meals[index].name = meal.name
      meals[index].date = meal.date
      meals[index].mealItems = meal.mealItems
    } else {
      meals.append(meal)
    }
    
    Task {
      do {
        let existingMeals = try await manager.getMeals()
        if existingMeals.contains(where: { $0.id == meal.id }) {
          try await manager.deleteMeal(meal)
        }
        try await manager.saveMeal(meal)
      } catch {
        print(error)
      }
    }
  }
  
  func delete(_ meal: Meal, manager: HealthKitManager) {
    guard let index = meals.indexOf(meal) else { return }
    meals.remove(at: index)
    
    Task {
      do {
        try await manager.deleteMeal(meal)
      } catch {
        print(error)
      }
    }
  }
  
  func delete(_ offsets: IndexSet, manager: HealthKitManager) {
    offsets
      .map { self.meals[$0] }
      .forEach { delete($0, manager: manager) }
  }
}

// MARK: - Load suggested target macros

extension Store {
  func setTargetMacrosToSuggested() {
    targetMacros = bodyMeasurements.suggestedTargetMacros
  }
}
