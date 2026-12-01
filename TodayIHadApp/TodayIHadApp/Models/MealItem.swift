import Foundation

struct MealItem: Identifiable {
  var id = UUID()
  var name: String
  var macros: Macros
}

extension MealItem {
  static func newMealItem() -> MealItem {
    .init(name: "", macros: .unit)
  }
}

extension Array where Element == MealItem {
  func indexOf(_ other: MealItem) -> Int? {
    firstIndex(where: { $0.id == other.id })
  }
}
