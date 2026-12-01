import Foundation

struct Meal: Identifiable {
  var id = UUID()
  var name: String
  var date: Date
  var mealItems: [MealItem]
}

extension Meal {
  static func newMeal() -> Meal {
    .init(name: "", date: Date(), mealItems: [])
  }
  
  var totalMacros: Macros {
    mealItems.map(\.macros).reduce(.unit) { $0.adding($1) }
  }
}

extension Array where Element == Meal {
  func indexOf(_ other: Meal) -> Int? {
    firstIndex(where: { $0.id == other.id })
  }
}
