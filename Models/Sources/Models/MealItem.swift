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
