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
  let weightKg = measurements.weight.kilogram
  let tdee = totalDailyEnergyExpenditure(for: measurements).kcal
  let rawEnergy = tdee + goal.energyAdjustment(forWeightKg: weightKg)
  let energy = Swift.max(rawEnergy, SuggestedTargets.energyFloor)
  let energyWasFloored = energy > rawEnergy

  var proteinGrams = weightKg * goal.proteinFactor
  var fatGrams = Swift.max(SuggestedTargets.fatFloorPerKilogram * weightKg, SuggestedTargets.fatEnergyShare * energy / SuggestedTargets.perGramFat)
  var carbsGrams = SuggestedTargets.carbs(energy: energy, proteinGrams: proteinGrams, fatGrams: fatGrams)
  var status: SuggestedTargets.Status = energyWasFloored ? .energyFloored : .balanced

  if carbsGrams < 0 {
    // Defensive: with the current fat formula this is already a no-op.
    fatGrams = Swift.max(fatGrams, SuggestedTargets.fatFloorPerKilogram * weightKg)
    carbsGrams = SuggestedTargets.carbs(energy: energy, proteinGrams: proteinGrams, fatGrams: fatGrams)
  }

  if carbsGrams < 0 {
    proteinGrams = weightKg * SuggestedTargets.proteinFallbackFactor
    carbsGrams = SuggestedTargets.carbs(energy: energy, proteinGrams: proteinGrams, fatGrams: fatGrams)
  }

  if carbsGrams < 0 {
    carbsGrams = 0
    status = .notEnergyBalanced
  }

  let macros = Macros(
    calories: .kcal(energy),
    proteins: .gram(proteinGrams),
    carbs: .gram(carbsGrams),
    fats: .gram(fatGrams)
  )

  return SuggestedTargets(
    macros: TargetMacros(macros: macros),
    status: status
  )
}

// MARK: - Calculation helpers

private extension SuggestedTargets {
  static let energyFloor: Double = 1200
  static let fatFloorPerKilogram: Double = 0.5
  static let fatEnergyShare: Double = 0.25
  static let proteinFallbackFactor: Double = 1.6

  static let perGramProtein: Double = 4
  static let perGramFat: Double = 9
  static let perGramCarbs: Double = 4

  static func carbs(
    energy: Double,
    proteinGrams: Double,
    fatGrams: Double
  ) -> Double {
    (energy - perGramProtein * proteinGrams - perGramFat * fatGrams) / perGramCarbs
  }
}

private extension DietGoal {
  func energyAdjustment(forWeightKg weightKg: Double) -> Double {
    switch self {
    case .weightLoss:
      -Swift.min(0.005 * weightKg * 7700 / 7, 500)
    case .maintenance:
      0
    case .muscleGain:
      Swift.min(0.0025 * weightKg * 7700 / 7, 300)
    }
  }

  var proteinFactor: Double {
    switch self {
    case .weightLoss: 2.0
    case .maintenance: 1.8
    case .muscleGain: 1.8
    }
  }
}
