import Observation

@Observable class Store {
  var myPersonalHealthData = PersonalHealthData(
    height: 0,
    weight: 0,
    targetMacros: .init(
      lowerBound: .unit,
      upperBound: .unit
    )
  )
  
  var meals: [Meal] = []
}

// MARK: - Manage Meal state

extension Store {
  func save(_ meal: Meal) {
    if let index = meals.indexOf(meal) {
      meals[index].name = meal.name
      meals[index].date = meal.date
      meals[index].mealItems = meal.mealItems
    } else {
      meals.append(meal)
    }
  }
  
  func delete(_ meal: Meal) {
    guard let index = meals.indexOf(meal) else { return }
    meals.remove(at: index)
  }
}
