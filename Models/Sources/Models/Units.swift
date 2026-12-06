// MARK: - Weight (kg/g)

public struct Weight: Sendable {
  public static func gram(_ grams: Double) -> Weight {
    .init(gram: grams)
  }
  
  public static func kilogram(_ kilograms: Double) -> Weight {
    .init(gram: kilograms * 1000)
  }

  public var gram: Double
  
  public var kilogram: Double {
    get {
      gram / 1000
    } set {
      gram = newValue * 1000
    }
  }
}

public extension Weight {
  static func + (lhs: Weight, rhs: Weight) -> Weight {
    .init(gram: lhs.gram + rhs.gram)
  }
}

// MARK: - Height (m)

public struct Height: Sendable {
  public static func meter(_ meters: Double) -> Height {
    .init(meter: meters)
  }
  
  public var meter: Double
}

// MARK: - Calories (kcal)

public struct Calorie: Sendable {
  public static func kcal(_ kcal: Double) -> Calorie {
    .init(kcal: kcal)
  }
  
  public var kcal: Double
}

public extension Calorie {
  static func + (lhs: Calorie, rhs: Calorie) -> Calorie {
    .init(kcal: lhs.kcal + rhs.kcal)
  }
  
  static func - (lhs: Calorie, rhs: Calorie) -> Calorie {
    .init(kcal: lhs.kcal - rhs.kcal)
  }
}
