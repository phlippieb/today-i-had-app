import Foundation

// TODO: Add notes, sync as metadata? not sure how to avoid duplicates in HK correlations

public struct Meal: Identifiable {
  public var id: UUID
  public var name: String
  public var date: Date
  public var mealItems: [MealItem]
  
  public init(
    id: UUID = UUID(),
    name: String = "",
    date: Date = Date(),
    mealItems: [MealItem] = []
  ) {
    self.id = id
    self.name = name
    self.date = date
    self.mealItems = mealItems
  }
}

public extension Meal {
    var macrosTotal: Macros {
      mealItems.map(\.macros).reduce(.zero, +)
    }
}

public extension Array where Element == Meal {
  func indexOf(_ other: Meal) -> Int? {
    firstIndex(where: { $0.id == other.id })
  }
}
