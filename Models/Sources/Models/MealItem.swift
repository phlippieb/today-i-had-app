import Foundation

public struct MealItem: Identifiable {
  public var id: UUID
  public var name: String
  public var macros: Macros
  
  public init(id: UUID = UUID(), name: String = "", macros: Macros = .zero) {
    self.id = id
    self.name = name
    self.macros = macros
  }
}

public extension Array where Element == MealItem {
  func indexOf(_ other: MealItem) -> Int? {
    firstIndex(where: { $0.id == other.id })
  }
}
