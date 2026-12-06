import Observation
import SwiftUI
import Models
import Health
import Domain

@Observable class Store {
  enum TargetMacrosMode {
    case custom(Macros)
    case suggested
  }
  
  var bodyMeasurements = BodyMeasurements(
    height: .meter(1.7),
    weight: .kilogram(70),
    age: 30, // TODO: Obtain
    sex: .male, // TODO: Obtain
    activityLevel: .light,
    dietGoal: .maintenance // TODO: Persist
  )
  var targetMacrosMode: TargetMacrosMode = .suggested
  var meals: [Meal] = []
  
  var targetMacros: Macros {
    switch self.targetMacrosMode {
    case .custom(let macros): macros
    case .suggested: suggestedTargets(for: bodyMeasurements, goal: bodyMeasurements.dietGoal).macros
    }
  }
}

// MARK: - Manage body measurements

extension Store {
  func loadBodyMeasurements(health: Health = .live) async throws {
    if let activityLevel = UserDefaultsManager().activityLevel {
      bodyMeasurements.activityLevel = activityLevel
    }
    if let dietGoal = UserDefaultsManager().dietGoal {
      bodyMeasurements.dietGoal = dietGoal
    }
    if let height = try? await health.bodyMeasurements.getHeight() {
      bodyMeasurements.height = height
    }
    if let weight = try? await health.bodyMeasurements.getBodyMass() {
      bodyMeasurements.weight = weight
    }
    if let age = try? await health.bodyMeasurements.getAge() {
      bodyMeasurements.age = age
    }
    if let sex = try? await health.bodyMeasurements.getSex() {
      bodyMeasurements.sex = sex
    }
  }
  
  func save(
    _ bodyMeasurements: Models.BodyMeasurements,
    health: Health = .live
  ) async {
    // Update local values
    self.bodyMeasurements = bodyMeasurements
    
    UserDefaultsManager().activityLevel = bodyMeasurements.activityLevel
    UserDefaultsManager().dietGoal = bodyMeasurements.dietGoal
    
    // Manager only writes if the value is different from the latest stored.
    try? await health.bodyMeasurements.setHeight(bodyMeasurements.height)
    try? await health.bodyMeasurements.setBodyMass(bodyMeasurements.weight)
    try? await health.bodyMeasurements.setAge(bodyMeasurements.age)
    try? await health.bodyMeasurements.setSex(bodyMeasurements.sex)
  }
}

// MARK: - Manage target macros state

extension Store {
  func save(_ mode: TargetMacrosMode) {
    // Update local values
    self.targetMacrosMode = mode
    
    // Save to UserDefaults
    switch mode {
    case .custom(let macros):
      UserDefaultsManager().useSuggestedTargetMacros = false
      UserDefaultsManager().targetMacros = macros
    case .suggested:
      UserDefaultsManager().useSuggestedTargetMacros = true
    }
  }
  
  func loadTargetMacros() {
    if
      !UserDefaultsManager().useSuggestedTargetMacros,
      let macros = UserDefaultsManager().targetMacros {
      self.targetMacrosMode = .custom(macros)
    } else {
      self.targetMacrosMode = .suggested
    }
  }
}

private extension Int {
  var nonZero: Int? {
    self == 0 ? nil : self
  }
}

// MARK: - Manage Meals state

extension Store {
  func loadMeals(health: Health = .live) async throws {
    self.meals = try await health.meals.getAll()
  }
  
  func save(_ meal: Meal, health: Health = .live) {
    if let index = meals.indexOf(meal) {
      meals[index].name = meal.name
      meals[index].date = meal.date
      meals[index].mealItems = meal.mealItems
    } else {
      meals.append(meal)
    }
    
    Task {
      do {
        let existingMeals = try await health.meals.getAll()
        if existingMeals.contains(where: { $0.id == meal.id }) {
          try await health.meals.remove(meal)
        }
        try await health.meals.put(meal)
      } catch {
        print(error)
      }
    }
  }
  
  func delete(_ meal: Meal, health: Health = .live) {
    guard let index = meals.indexOf(meal) else { return }
    meals.remove(at: index)
    
    Task {
      do {
        try await health.meals.remove(meal)
      } catch {
        print(error)
      }
    }
  }
  
  func delete(_ offsets: IndexSet, health: Health = .live) {
    offsets
      .map { self.meals[$0] }
      .forEach { delete($0, health: health) }
  }
}
