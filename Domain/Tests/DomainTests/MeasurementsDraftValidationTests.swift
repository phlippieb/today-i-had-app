import Models
import Testing

@testable import Domain

@Suite("Measurements draft validation")
struct MeasurementsDraftValidationTests {
  @Test("A complete, in-range draft validates")
  func validDraft() {
    let draft = measurementsDraft(height: 1.8, weight: 80, age: 30, sex: .male)

    guard case .success(let measurements) = draft.validatedMeasurements() else {
      Issue.record("Expected validation to succeed")
      return
    }

    #expect(measurements.height.meter == 1.8)
    #expect(measurements.weight.kilogram == 80)
    #expect(measurements.age == 30)
    #expect(measurements.sex == .male)
    #expect(measurements.activityLevel == .light)
    #expect(measurements.dietGoal == .maintenance)
  }

  @Test("Missing fields are reported together")
  func missingFields() {
    expectIssues(
      measurementsDraft(height: nil, weight: nil, age: nil, sex: nil),
      [.height: .missing, .weight: .missing, .age: .missing, .sex: .missing]
    )
  }

  @Test("Only missing fields are reported")
  func partialDraft() {
    expectIssues(
      measurementsDraft(height: 1.8, weight: nil, age: 30, sex: nil),
      [.weight: .missing, .sex: .missing]
    )
  }

  @Test("Boundary values are accepted")
  func inclusiveBounds() {
    #expect(isSuccess(measurementsDraft(height: 0.5)))
    #expect(isSuccess(measurementsDraft(height: 2.5)))
    #expect(isSuccess(measurementsDraft(weight: 20)))
    #expect(isSuccess(measurementsDraft(weight: 400)))
    #expect(isSuccess(measurementsDraft(age: 13)))
    #expect(isSuccess(measurementsDraft(age: 120)))
  }

  @Test("Out-of-range values are reported")
  func outOfRange() {
    expectIssues(measurementsDraft(height: 0.499), [.height: .outOfRange])
    expectIssues(measurementsDraft(height: 2.501), [.height: .outOfRange])
    expectIssues(measurementsDraft(weight: 19.999), [.weight: .outOfRange])
    expectIssues(measurementsDraft(weight: 400.001), [.weight: .outOfRange])
    expectIssues(measurementsDraft(age: 12.999), [.age: .outOfRange])
    expectIssues(measurementsDraft(age: 120.001), [.age: .outOfRange])
  }

  @Test("Missing and out-of-range issues are collected together")
  func collectsAllIssues() {
    expectIssues(
      measurementsDraft(height: 0.4, weight: nil, age: 121, sex: nil),
      [.height: .outOfRange, .weight: .missing, .age: .outOfRange, .sex: .missing]
    )
  }

  @Test("Non-finite values are out of range")
  func nonFinite() {
    expectIssues(measurementsDraft(height: .infinity), [.height: .outOfRange])
    expectIssues(measurementsDraft(weight: .nan), [.weight: .outOfRange])
    expectIssues(measurementsDraft(age: .infinity), [.age: .outOfRange])
  }
}

private func measurementsDraft(
  height: Double? = 1.8,
  weight: Double? = 80,
  age: Double? = 30,
  sex: Sex? = .male
) -> MeasurementsDraft {
  MeasurementsDraft(
    height: height.map { .meter($0) },
    weight: weight.map { .kilogram($0) },
    age: age,
    sex: sex,
    activityLevel: .light,
    dietGoal: .maintenance
  )
}

private func isSuccess(_ draft: MeasurementsDraft) -> Bool {
  if case .success = draft.validatedMeasurements() { true } else { false }
}

private func expectIssues(
  _ draft: MeasurementsDraft,
  _ expected: [MeasurementsError.Field: MeasurementsError.Issue]
) {
  switch draft.validatedMeasurements() {
  case .success:
    Issue.record("Expected validation to fail")
  case .failure(let error):
    #expect(error.issues == expected)
  }
}
