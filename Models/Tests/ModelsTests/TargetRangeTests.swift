import Testing
@testable import Models

@Test func testTargetRanges() {
  #expect(that(100, .plusMinus(5), equals: 95...105))
  #expect(that(100, .plusMinusPercent(0.05), equals: 95...105))
  #expect(that(100, .plusMinus(5).minTolerance(10), equals: 90...110))
  #expect(that(100, .plusMinus(5).floor(100), equals: 100...110))
}

private func that(
  _ value: Double,
  _ range: TargetRange,
  equals expectedRange: ClosedRange<Double>
) -> Bool {
  range.bounds(value) == expectedRange
}
