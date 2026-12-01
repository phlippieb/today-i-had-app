import Foundation

struct MealItem: Identifiable {
  let id = UUID()
  var name: String
  var macros: Macros
}
