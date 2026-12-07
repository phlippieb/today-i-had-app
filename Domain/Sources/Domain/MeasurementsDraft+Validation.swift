import Models

public struct MeasurementsError: Error, Equatable, Sendable {
  public var issues: [Field: Issue]

  public enum Field: Hashable, Sendable {
    case height, weight, age, sex
  }

  public enum Issue: Equatable, Sendable {
    case missing
    case outOfRange
  }

  public init(issues: [Field: Issue]) {
    self.issues = issues
  }
}

public extension MeasurementsDraft {
  static let heightRange: ClosedRange<Double> = 0.5...2.5
  static let weightRange: ClosedRange<Double> = 20...400
  static let ageRange: ClosedRange<Double> = 13...120

  func validatedMeasurements() -> Result<BodyMeasurements, MeasurementsError> {
    var issues: [MeasurementsError.Field: MeasurementsError.Issue] = [:]

    if let height {
      if !Self.heightRange.contains(height.meter) {
        issues[.height] = .outOfRange
      }
    } else {
      issues[.height] = .missing
    }

    if let weight {
      if !Self.weightRange.contains(weight.kilogram) {
        issues[.weight] = .outOfRange
      }
    } else {
      issues[.weight] = .missing
    }

    if let age {
      if !Self.ageRange.contains(age) {
        issues[.age] = .outOfRange
      }
    } else {
      issues[.age] = .missing
    }

    if sex == nil {
      issues[.sex] = .missing
    }

    guard issues.isEmpty else {
      return .failure(MeasurementsError(issues: issues))
    }

    guard let height, let weight, let age, let sex else {
      // Unreachable: missing values are recorded above.
      return .failure(MeasurementsError(issues: issues))
    }

    return .success(
      BodyMeasurements(
        height: height,
        weight: weight,
        age: age,
        sex: sex,
        activityLevel: activityLevel,
        dietGoal: dietGoal
      )
    )
  }
}
