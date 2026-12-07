import Models
import Testing

@testable import Domain

@Suite("Total daily energy expenditure")
struct TotalDailyEnergyExpenditureTests {
  @Test("TDEE equals Mifflin-St Jeor BMR multiplied by the activity factor")
  func matchesBMRTimesActivityFactor() {
    let cases: [(weightKg: Double, heightCm: Double, age: Double, sex: Sex, activityLevel: ActivityLevel)] = [
      (80, 180, 30, .male, .sedentary),
      (80, 180, 30, .male, .light),
      (80, 180, 30, .male, .moderate),
      (80, 180, 30, .male, .heavy),
      (80, 180, 30, .male, .extreme),
      (65, 165, 30, .female, .sedentary),
      (65, 165, 30, .female, .moderate),
      (65, 165, 30, .female, .extreme),
      (70, 170, 40, .other, .light),
      (100, 190, 25, .male, .heavy),
    ]

    for c in cases {
      let actual = totalDailyEnergyExpenditure(
        for: tdeeMeasurements(
          weightKg: c.weightKg,
          heightCm: c.heightCm,
          age: c.age,
          sex: c.sex,
          activityLevel: c.activityLevel
        )
      ).kcal
      let expected = mifflinStJeorKcal(
        weightKg: c.weightKg,
        heightCm: c.heightCm,
        age: c.age,
        sex: c.sex
      ) * tdeeFactor(for: c.activityLevel)
      #expect(
        abs(actual - expected) < 0.01,
        "TDEE for \(c.sex), \(c.weightKg) kg, \(c.heightCm) cm, \(c.age) y, \(c.activityLevel) was \(actual), expected \(expected)"
      )
    }
  }

  @Test("Each activity level uses the standard multiplier")
  func standardMultipliers() {
    // Mifflin-St Jeor for a 80 kg, 180 cm, 30 year old male: 1780 kcal.
    let expected: [(ActivityLevel, Double)] = [
      (.sedentary, 2492),
      (.light, 2759),
      (.moderate, 3026),
      (.heavy, 3382),
      (.extreme, 3738),
    ]

    for (activityLevel, expectedKcal) in expected {
      let actual = totalDailyEnergyExpenditure(
        for: tdeeMeasurements(
          weightKg: 80,
          heightCm: 180,
          age: 30,
          sex: .male,
          activityLevel: activityLevel
        )
      ).kcal
      #expect(
        abs(actual - expectedKcal) < 0.01,
        "TDEE for \(activityLevel) was \(actual), expected \(expectedKcal)"
      )
    }
  }

  @Test("TDEE increases with activity level")
  func increasesWithActivityLevel() {
    let levels = ActivityLevel.allCases
    var previous = -Double.infinity

    for activityLevel in levels {
      let tdee = totalDailyEnergyExpenditure(
        for: tdeeMeasurements(weightKg: 80, heightCm: 180, age: 30, sex: .male, activityLevel: activityLevel)
      ).kcal
      #expect(tdee > previous, "TDEE did not increase from the previous activity level at \(activityLevel)")
      previous = tdee
    }
  }
}

private func mifflinStJeorKcal(
  weightKg: Double,
  heightCm: Double,
  age: Double,
  sex: Sex
) -> Double {
  let base = (10 * weightKg) + (6.25 * heightCm) - (5 * age)
  switch sex {
  case .male: return base + 5
  case .female: return base - 161
  case .other: return base - 78
  }
}

private func tdeeFactor(for activityLevel: ActivityLevel) -> Double {
  switch activityLevel {
  case .sedentary: 1.4
  case .light: 1.55
  case .moderate: 1.7
  case .heavy: 1.9
  case .extreme: 2.1
  }
}

private func tdeeMeasurements(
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
