typealias Kcals = UInt8
typealias Grams = UInt8

struct Macros {
  var kcals: Kcals
  var protein: Grams
  var carbs: Grams
  var fats: Grams
}

extension Macros {
  static let unit = Macros(kcals: 0, protein: 0, carbs: 0, fats: 0)
  
  func adding(_ other: Macros) -> Macros {
    .init(
      kcals: self.kcals + other.kcals,
      protein: self.protein + other.protein,
      carbs: self.carbs + other.carbs,
      fats: self.fats + other.fats
    )
  }
}
