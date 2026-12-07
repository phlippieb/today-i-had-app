import Models
import Testing

@testable import Domain

@Suite("BMI")
struct BMITests {
  @Test("BMI equals weight divided by height squared")
  func matchesFormula() {
    let cases: [(weightKg: Double, heightM: Double, expectedBMI: Double)] = [
      (45, 1.50, 20),
      (55, 1.60, 21.484375),
      (60, 1.65, 22.0385674931),
      (70, 1.75, 22.8571428571),
      (90, 1.80, 27.7777777778),
      (100, 2.00, 25),
      (120, 1.70, 41.5224913495),
    ]

    for c in cases {
      let bmi = bmiMeasurements(weightKg: c.weightKg, heightM: c.heightM).bmi
      #expect(
        abs(bmi - c.expectedBMI) < 0.0001,
        "BMI for \(c.weightKg) kg at \(c.heightM) m was \(bmi), expected \(c.expectedBMI)"
      )
    }
  }

  @Test("BMI is independent of age, sex, and activity level")
  func independentOfOtherMeasurements() {
    let reference = bmiMeasurements(weightKg: 70, heightM: 1.75).bmi

    for sex in Sex.allCases {
      for activityLevel in ActivityLevel.allCases {
        let bmi = bmiMeasurements(
          weightKg: 70,
          heightM: 1.75,
          age: 55,
          sex: sex,
          activityLevel: activityLevel
        ).bmi
        #expect(
          bmi == reference,
          "BMI changed for sex \(sex) and activity level \(activityLevel)"
        )
      }
    }
  }

  @Test("BMI is zero when height is zero")
  func zeroHeight() {
    let bmi = bmiMeasurements(weightKg: 70, heightM: 0).bmi
    #expect(bmi == 0, "BMI with zero height was \(bmi), expected 0")
  }
}

private func bmiMeasurements(
  weightKg: Double,
  heightM: Double,
  age: Double = 30,
  sex: Sex = .male,
  activityLevel: ActivityLevel = .moderate
) -> BodyMeasurements {
  BodyMeasurements(
    height: .meter(heightM),
    weight: .kilogram(weightKg),
    age: age,
    sex: sex,
    activityLevel: activityLevel,
    dietGoal: .maintenance
  )
}
