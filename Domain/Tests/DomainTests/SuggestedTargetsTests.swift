import Models
import Testing

@testable import Domain

@Suite("Suggested targets")
struct SuggestedTargetsTests {
  @Test("Standard male across goals")
  func standardMale() {
    let m = measurements(weightKg: 80, heightCm: 180, age: 30, sex: .male, activityLevel: .moderate)

    expectTargets(m, goal: .weightLoss, energy: 2586, protein: 160, fat: 71.833333, carbs: 324.875)
    expectTargets(m, goal: .maintenance, energy: 3026, protein: 144, fat: 84.055556, carbs: 423.375)
    expectTargets(m, goal: .muscleGain, energy: 3246, protein: 144, fat: 90.166667, carbs: 464.625)
  }

  @Test("Standard female across goals")
  func standardFemale() {
    let m = measurements(weightKg: 65, heightCm: 165, age: 30, sex: .female, activityLevel: .light)

    expectTargets(m, goal: .weightLoss, energy: 1766.387500, protein: 130, fat: 49.066319, carbs: 201.197656)
    expectTargets(m, goal: .maintenance, energy: 2123.887500, protein: 117, fat: 58.996875, carbs: 281.228906)
    expectTargets(m, goal: .muscleGain, energy: 2302.637500, protein: 117, fat: 63.962153, carbs: 314.744531)
  }

  @Test("Activity level coverage")
  func activityLevelCoverage() {
    let base = (weightKg: 80.0, heightCm: 180.0, age: 30.0, sex: Sex.male)

    let cases: [(ActivityLevel, energy: Double, fat: Double, carbs: Double)] = [
      (.sedentary, 2492, 69.222222, 323.250000),
      (.light, 2759, 76.638889, 373.312500),
      (.moderate, 3026, 84.055556, 423.375000),
      (.heavy, 3382, 93.944444, 490.125000),
      (.extreme, 3738, 103.833333, 556.875000),
    ]

    for c in cases {
      let m = measurements(
        weightKg: base.weightKg,
        heightCm: base.heightCm,
        age: base.age,
        sex: base.sex,
        activityLevel: c.0
      )
      expectTargets(m, goal: .maintenance, energy: c.energy, protein: 144, fat: c.fat, carbs: c.carbs)
    }
  }

  @Test("Sex .other uses the midpoint adjustment")
  func otherSex() {
    let m = measurements(weightKg: 70, heightCm: 170, age: 40, sex: .other, activityLevel: .light)

    expectTargets(m, goal: .maintenance, energy: 2300.975000, protein: 126, fat: 63.915972, carbs: 305.432812)
    expectTargets(m, goal: .weightLoss, energy: 1915.975000, protein: 140, fat: 53.221528, carbs: 219.245312)
  }

  @Test("Rate adjustments are capped")
  func rateCaps() {
    let lossCap = measurements(weightKg: 100, heightCm: 180, age: 40, sex: .male, activityLevel: .sedentary)
    expectTargets(lossCap, goal: .weightLoss, energy: 2202, protein: 200, fat: 61.166667, carbs: 212.875000)

    let gainCap = measurements(weightKg: 120, heightCm: 185, age: 35, sex: .male, activityLevel: .light)
    expectTargets(gainCap, goal: .muscleGain, energy: 3688.687500, protein: 216, fat: 102.463542, carbs: 475.628906)
  }

  @Test("Energy target is floored at 1200 kcal")
  func energyFloor() {
    let m = measurements(weightKg: 40, heightCm: 140, age: 80, sex: .female, activityLevel: .sedentary)

    expectTargets(
      m, goal: .weightLoss,
      energy: 1200, protein: 80, fat: 33.333333, carbs: 145,
      status: .energyFloored
    )
  }

  @Test("Fat floor wins over the percentage target")
  func fatFloor() {
    let m = measurements(weightKg: 100, heightCm: 140, age: 90, sex: .female, activityLevel: .sedentary)

    expectTargets(m, goal: .maintenance, energy: 1769.6, protein: 180, fat: 50, carbs: 149.9)
  }

  @Test("Protein falls back to 1.6 g/kg to balance carbs")
  func proteinFallback() {
    let m = measurements(weightKg: 100, heightCm: 155, age: 120, sex: .female, activityLevel: .sedentary)

    expectTargets(
      m, goal: .weightLoss,
      energy: 1200, protein: 160, fat: 50, carbs: 27.5,
      status: .energyFloored
    )
  }

  @Test("Carbs clamp at zero and mark the result unbalanced")
  func carbClamp() {
    let m = measurements(weightKg: 112, heightCm: 135, age: 120, sex: .female, activityLevel: .sedentary)

    expectTargets(
      m, goal: .weightLoss,
      energy: 1200, protein: 179.2, fat: 56, carbs: 0,
      status: .notEnergyBalanced
    )
  }
}

private func expectTargets(
  _ measurements: BodyMeasurements,
  goal: DietGoal,
  energy: Double,
  protein: Double,
  fat: Double,
  carbs: Double,
  status: SuggestedTargets.Status = .balanced
) {
  let result = suggestedTargets(for: measurements, goal: goal)
  let macros = result.macros.macros

  #expect(abs(macros.calories.kcal - energy) < 0.001, "Energy was \(macros.calories.kcal), expected \(energy)")
  #expect(abs(macros.proteins.gram - protein) < 0.001, "Protein was \(macros.proteins.gram), expected \(protein)")
  #expect(abs(macros.fats.gram - fat) < 0.001, "Fat was \(macros.fats.gram), expected \(fat)")
  #expect(abs(macros.carbs.gram - carbs) < 0.001, "Carbs were \(macros.carbs.gram), expected \(carbs)")
  #expect(result.status == status, "Status was \(result.status), expected \(status)")

  if status != .notEnergyBalanced {
    let total = 4 * macros.proteins.gram + 9 * macros.fats.gram + 4 * macros.carbs.gram
    #expect(abs(total - energy) < 0.01, "Macros summed to \(total) kcal, expected \(energy)")
  }
}

private func measurements(
  weightKg: Double,
  heightCm: Double,
  age: Double,
  sex: Sex,
  activityLevel: ActivityLevel
) -> BodyMeasurements {
  BodyMeasurements(
    height: .meter(heightCm / 100),
    weight: .kilogram(weightKg),
    age: age,
    sex: sex,
    activityLevel: activityLevel,
    dietGoal: .maintenance
  )
}
