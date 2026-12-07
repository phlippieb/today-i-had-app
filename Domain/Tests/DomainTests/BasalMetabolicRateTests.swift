import Models
import Testing

@testable import Domain

@Suite("Basal metabolic rate")
struct BasalMetabolicRateTests {
  @Test("BMR matches the Mifflin-St Jeor equation")
  func matchesMifflinStJeor() {
    let cases: [(weightKg: Double, heightCm: Double, age: Double, sex: Sex)] = [
      (80, 180, 30, .male),
      (65, 165, 30, .female),
      (55, 160, 45, .female),
      (100, 190, 25, .male),
      (70, 170, 40, .other),
      (60, 170, 70, .male),
      (90, 155, 22, .female),
    ]

    for c in cases {
      let actual = basalMetabolicRate(
        for: bmrMeasurements(
          weightKg: c.weightKg,
          heightCm: c.heightCm,
          age: c.age,
          sex: c.sex
        )
      ).kcal
      let expected = mifflinStJeorKcal(
        weightKg: c.weightKg,
        heightCm: c.heightCm,
        age: c.age,
        sex: c.sex
      )
      #expect(
        abs(actual - expected) < 0.001,
        "BMR for \(c.sex), \(c.weightKg) kg, \(c.heightCm) cm, \(c.age) y was \(actual), expected \(expected)"
      )
    }
  }

  @Test("BMR does not depend on activity level")
  func independentOfActivityLevel() {
    let measurements = bmrMeasurements(weightKg: 80, heightCm: 180, age: 30, sex: .male)
    let reference = basalMetabolicRate(for: measurements).kcal

    for activityLevel in ActivityLevel.allCases {
      var varied = measurements
      varied.activityLevel = activityLevel
      let bmr = basalMetabolicRate(for: varied).kcal
      #expect(bmr == reference, "BMR changed for activity level \(activityLevel)")
    }
  }

  @Test("Sex adjustment matches the Mifflin-St Jeor constants")
  func sexAdjustment() {
    let base = (weightKg: 80.0, heightCm: 180.0, age: 30.0)

    let male = basalMetabolicRate(
      for: bmrMeasurements(weightKg: base.weightKg, heightCm: base.heightCm, age: base.age, sex: .male)
    ).kcal
    let female = basalMetabolicRate(
      for: bmrMeasurements(weightKg: base.weightKg, heightCm: base.heightCm, age: base.age, sex: .female)
    ).kcal
    let other = basalMetabolicRate(
      for: bmrMeasurements(weightKg: base.weightKg, heightCm: base.heightCm, age: base.age, sex: .other)
    ).kcal

    #expect(abs((male - other) - 83) < 0.001, "Male BMR should be 83 kcal above .other")
    #expect(abs((other - female) - 83) < 0.001, ".other BMR should be 83 kcal above female")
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

private func bmrMeasurements(
  weightKg: Double,
  heightCm: Double,
  age: Double,
  sex: Sex,
  activityLevel: ActivityLevel = .moderate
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
