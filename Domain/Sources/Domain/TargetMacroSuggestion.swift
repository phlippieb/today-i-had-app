import Models

func suggestedTargets(
  for measurements: BodyMeasurements,
  goal: DietGoal,
) -> TargetMacros {
  let kcals = totalDailyEnergyExpenditure(for: measurements) + goal.caloriesAdjustmentAmount
  let proteins = measurements.weight.rawValue * goal.proteinGramsPerKilogramBodyweight
  let fats = measurements.weight.rawValue * goal.fatGramsPerKilogramBodyweight
  let remainingKcalsForCarbs = kcals - (proteins*Kcals.perGramProtein) - (fats*Kcals.perGramFats)
  let carbs = remainingKcalsForCarbs/Kcals.perGramCarbs
  return .init(kcals: kcals, proteins: proteins, carbs: carbs, fats: fats)
}

private extension DietGoal {
  var caloriesAdjustmentAmount: Double {
    switch self {
    case .weightLoss: -300
    case .maintenance: 0
    case .muscleGain: +300
    }
  }
  
  var proteinGramsPerKilogramBodyweight: ClosedRange<Double> {
    switch self {
    case .weightLoss: 2.2 ... 2.6
    case .maintenance: 2.0 ... 2.4
    case .muscleGain: 1.8 ... 2.2
    }
  }
  
  var fatGramsPerKilogramBodyweight: ClosedRange<Double> {
    switch self {
    case .weightLoss: 0.6 ... 0.8
    case .maintenance: 0.65 ... 0.85
    case .muscleGain: 0.7 ... 0.9
    }
  }
}

private extension Kcals {
  static let perGramProtein: Double = 4
  static let perGramFats: Double = 9
  static let perGramCarbs: Double = 4
}

private extension ClosedRange where Bound: Numeric {
  static func * (lhs: ClosedRange<Bound>, rhs: Bound) -> ClosedRange<Bound> {
    (lhs.lowerBound * rhs)...(lhs.upperBound * rhs)
  }
  
  static func * (lhs: Bound, rhs: ClosedRange<Bound>) -> ClosedRange<Bound> {
    rhs * lhs
  }
  
  static func - (lhs: ClosedRange<Bound>, rhs: Bound) -> ClosedRange<Bound> {
    (lhs.lowerBound - rhs)...(lhs.upperBound - rhs)
  }
  
  static func - (lhs: Bound, rhs: ClosedRange<Bound>) -> ClosedRange<Bound> {
    (lhs - rhs.lowerBound)...(lhs - rhs.upperBound)
  }
  
  static func - (lhs: ClosedRange<Bound>, rhs: ClosedRange<Bound>) -> ClosedRange<Bound> {
    (lhs.lowerBound - rhs.lowerBound)...(lhs.upperBound - rhs.upperBound)
  }
}

private extension ClosedRange where Bound: FloatingPoint {
  static func / (lhs: ClosedRange<Bound>, rhs: Bound) -> ClosedRange<Bound> {
    (lhs.lowerBound / rhs)...(lhs.upperBound / rhs)
  }
}

private extension TargetMacros {
  init(
    kcals: Double,
    proteins: ClosedRange<Double>,
    carbs: ClosedRange<Double>,
    fats: ClosedRange<Double>
  ) {
    self.init(
      lowerBound: .init(
        kcals: kcals,
        proteins: proteins.lowerBound,
        carbs: carbs.lowerBound,
        fats: fats.lowerBound
      ),
      upperBound: .init(
        kcals: kcals,
        proteins: proteins.upperBound,
        carbs: carbs.upperBound,
        fats: fats.upperBound
      )
    )
  }
}

private extension Macros {
  init(
    kcals: Double,
    proteins: Double,
    carbs: Double,
    fats: Double
  ) {
    self.init(
      kcals: Kcals(Int(kcals)),
      protein: Grams(Int(proteins)),
      carbs: Grams(Int(carbs)),
      fats: Grams(Int(fats))
    )
  }
}
