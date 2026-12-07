import Models

// MARK: - Target Calculation

public struct SuggestedTargets {
  public var macros: TargetMacros
  public var status: Status

  public enum Status: Sendable, Equatable {
    case balanced
    case energyFloored
    case notEnergyBalanced
  }

  public init(macros: TargetMacros, status: Status) {
    self.macros = macros
    self.status = status
  }
}

public func suggestedTargets(
  for measurements: BodyMeasurements,
  goal: DietGoal,
) -> SuggestedTargets {
  let calories = suggestedCalories(for: measurements, goal: goal)
  let proteins = suggestedProteins(for: measurements.weight, goal: goal)
  let fats = suggestedFats(for: measurements.weight, goal: goal)
  let carbs = remainingCarbs(from: calories, proteins: proteins, fats: fats)

  let macros = Macros(
    calories: calories,
    proteins: proteins,
    carbs: carbs,
    fats: fats
  )

  return SuggestedTargets(
    macros: TargetMacros(macros: macros),
    status: .balanced
  )
}

private func suggestedCalories(
  for measurements: BodyMeasurements,
  goal: DietGoal
) -> Calorie {
  totalDailyEnergyExpenditure(for: measurements) + goal.caloriesAdjustmentAmount
}

private func suggestedProteins(
  for weight: Weight,
  goal: DietGoal
) -> Weight {
  .gram(weight.kilogram * goal.gramProteinPerKilogramBodyweight.gram)
}

private func suggestedFats(
  for weight: Weight,
  goal: DietGoal
) -> Weight {
  .gram(weight.kilogram * goal.gramFatPerKilogramBodyweight.gram)
}

private func remainingCarbs(
  from calories: Calorie,
  proteins: Weight,
  fats: Weight
) -> Weight {
  let proteinsKcal = proteins.gram * Calorie.perGramProtein.kcal
  let fatsKcal = fats.gram * Calorie.perGramFats.kcal
  let remaining = calories.kcal - proteinsKcal - fatsKcal
  return .gram(remaining / Calorie.perGramCarbs.kcal)
}

// MARK: - Constants

private extension DietGoal {
  var caloriesAdjustmentAmount: Calorie {
    switch self {
    case .weightLoss: .kcal(-300)
    case .maintenance: .kcal(0)
    case .muscleGain: .kcal(+300)
    }
  }
  
  var gramProteinPerKilogramBodyweight: Weight {
    switch self {
    case .weightLoss: .gram(2.4)
    case .maintenance: .gram(2.2)
    case .muscleGain: .gram(2.0)
    }
  }
  
  var gramFatPerKilogramBodyweight: Weight {
    switch self {
    case .weightLoss: .gram(0.7)
    case .maintenance: .gram(0.75)
    case .muscleGain: .gram(0.8)
    }
  }
}

private extension Calorie {
  static let perGramProtein: Self = .kcal(4)
  static let perGramFats: Self = .kcal(9)
  static let perGramCarbs: Self = .kcal(4)
}
