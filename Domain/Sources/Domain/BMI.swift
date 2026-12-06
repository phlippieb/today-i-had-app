import Models

extension BodyMeasurements {
  public var bmi: KilogramsPerSquareMeter {
    .init(
      (height > 0)
      ? (weight.rawValue / height.rawValue * height.rawValue)
      : 0
    )
  }
}
