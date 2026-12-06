import Models

public func suggestedTargets(
  for measurements: BodyMeasurements,
  goal: DietGoal,
) -> TargetMacros {
  let calories = suggestedCalories(for: measurements, goal: goal)
  let proteins = suggestedProteinsGram(for: measurements.weight, goal: goal)
  let fats = suggestedFatsGram(for: measurements.weight, goal: goal)
  let carbs = remainingCarbs(from: calories, proteins: proteins, fats: fats)
  return .init(calories: calories, proteins: proteins, carbs: carbs, fats: fats)
}

private func suggestedCalories(for measurements: BodyMeasurements, goal: DietGoal) -> Calorie {
  totalDailyEnergyExpenditure(for: measurements) + goal.caloriesAdjustmentAmount
}

private func suggestedProteinsGram(
  for weight: Weight,
  goal: DietGoal
) -> ClosedRange<Double> {
  weight.kilogram * goal.proteinGramsPerKilogramBodyweight
}

private func suggestedFatsGram(
  for weight: Weight,
  goal: DietGoal
) -> ClosedRange<Double> {
  weight.kilogram * goal.fatGramsPerKilogramBodyweight
}

private func remainingCarbs(
  from calories: Calorie,
  proteins: ClosedRange<Double>,
  fats: ClosedRange<Double>
) -> (Weight, Weight) {
  let lowerBound = remainingCarbsWeight(
    from: calories,
    proteins: .gram(proteins.lowerBound),
    fats: .gram(fats.lowerBound)
  )
  let upperBound = remainingCarbsWeight(
    from: calories,
    proteins: .gram(proteins.upperBound),
    fats: .gram(fats.upperBound)
  )
  return (lowerBound, upperBound)
}

private func remainingCarbsWeight(
  from calories: Calorie,
  proteins: Weight,
  fats: Weight
) -> Weight {
  .gram(
    remainingCarbsCalories(
      from: calories,
      proteins: proteins,
      fats: fats
    ).kcal / Calorie.perGramCarbs.kcal
  )
}
private func remainingCarbsCalories(
  from calories: Calorie,
  proteins: Weight,
  fats: Weight
) -> Calorie {
  calories
  - .kcal(proteins.gram * Calorie.perGramProtein.kcal)
  - .kcal(fats.gram * Calorie.perGramFats.kcal)
}

private extension DietGoal {
  var caloriesAdjustmentAmount: Calorie {
    switch self {
    case .weightLoss: .kcal(-300)
    case .maintenance: .kcal(0)
    case .muscleGain: .kcal(+300)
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

private extension Calorie {
  static let perGramProtein: Self = .kcal(4)
  static let perGramFats: Self = .kcal(9)
  static let perGramCarbs: Self = .kcal(4)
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
    calories: Calorie,
    proteins: ClosedRange<Double>,
    carbs: (Weight, Weight),
    fats: ClosedRange<Double>
  ) {
    self.init(
      lowerBound: .init(
        calories: calories,
        proteins: proteins.lowerBound,
        carbs: carbs.0,
        fats: fats.lowerBound
      ),
      upperBound: .init(
        calories: calories,
        proteins: proteins.upperBound,
        carbs: carbs.1,
        fats: fats.upperBound
      )
    )
  }
}

private extension Macros {
  init(
    calories: Calorie,
    proteins: Double,
    carbs: Weight,
    fats: Double
  ) {
    self.init(
      calories: calories,
      proteins: .gram(proteins),
      carbs: carbs,
      fats: .gram(fats)
    )
  }
}
