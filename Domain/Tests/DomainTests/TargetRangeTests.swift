import Testing
@testable import Domain

@Suite("Target ranges")
struct TargetRangeTests {
  @Test("Plus/minus uses an absolute tolerance")
  func plusMinus() {
    #expect(that(100, .plusMinus(5), equals: 95...105))
  }

  @Test("Plus/minus percent uses a proportional tolerance")
  func plusMinusPercent() {
    #expect(that(100, .plusMinusPercent(0.05), equals: 95...105))
  }

  @Test("Minimum tolerance uses the larger of the percentage and the minimum")
  func minimumToleranceUsesLargerValue() {
    // The minimum tolerance binds.
    #expect(that(100, .plusMinus(5).minTolerance(10), equals: 90...110))

    // The percentage tolerance binds; it must not be capped at the minimum.
    #expect(that(1000, .plusMinusPercent(0.05).minTolerance(10), equals: 950...1050))
  }

  @Test("Floor clamps the lower bound without shifting the upper bound")
  func floorClampsLowerBoundOnly() {
    #expect(that(100, .plusMinus(5).floor(100), equals: 100...105))
  }

  @Test("A floored calorie target stays inside its range")
  func flooredCalorieTargetStaysInsideRange() {
    let range: TargetRange = .plusMinusPercent(0.05).minTolerance(100).floor(1200)
    #expect(that(1200, range, equals: 1200...1300))
  }

  @Test("A low carb residual is not floored")
  func lowCarbResidualHasNoFloor() {
    #expect(that(27.5, .plusMinusPercent(0.1), equals: 24.75...30.25))
  }
}

private func that(
  _ value: Double,
  _ range: TargetRange,
  equals expectedRange: ClosedRange<Double>
) -> Bool {
  range.bounds(value) == expectedRange
}
