import Foundation

struct Meal {
  var name: String
  var date: Date
  var mealItems: [MealItem]
}

extension Meal {
  var totalMacros: Macros {
    mealItems.map(\.macros).reduce(.unit) { $0.adding($1) }
  }
}
