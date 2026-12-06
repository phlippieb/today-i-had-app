import Tagged

public typealias Kcals = Tagged<Macros, Int>
public typealias Grams = Tagged<Macros, Int>

public struct Macros : Sendable{
  public var kcals: Kcals
  public var protein: Grams
  public var carbs: Grams
  public var fats: Grams
  
  public init(kcals: Kcals, protein: Grams, carbs: Grams, fats: Grams) {
    self.kcals = kcals
    self.protein = protein
    self.carbs = carbs
    self.fats = fats
  }
}

public extension Macros {
 static let zero = Macros(kcals: 0, protein: 0, carbs: 0, fats: 0)
 
 func adding(_ other: Macros) -> Macros {
   .init(
     kcals: self.kcals + other.kcals,
     protein: self.protein + other.protein,
     carbs: self.carbs + other.carbs,
     fats: self.fats + other.fats
   )
 }
}
