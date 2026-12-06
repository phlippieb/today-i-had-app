import Tagged

public struct Macros : Sendable{
  public var calories: Calorie
  public var proteins: Weight
  public var carbs: Weight
  public var fats: Weight
  
  public init(calories: Calorie, proteins: Weight, carbs: Weight, fats: Weight) {
    self.calories = calories
    self.proteins = proteins
    self.carbs = carbs
    self.fats = fats
  }
}

public extension Macros {
  static let zero = Macros(
    calories: .kcal(0),
    proteins: .gram(0),
    carbs: .gram(0),
    fats: .gram(0)
  )
  
  static func == (lhs: Macros, rhs: Macros) -> Bool {
    true // TODO
  }
  
  static func + (lhs: Macros, rhs: Macros) -> Macros {
    .init(
      calories: lhs.calories+rhs.calories,
      proteins: lhs.proteins+rhs.proteins,
      carbs: lhs.carbs+rhs.carbs,
      fats: lhs.fats+rhs.fats
    )
  }
}
