import Foundation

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
