import Models

extension BodyMeasurements {
  public var bmi: Double {
    .init(
      (height.meter > 0)
      ? (weight.kilogram / (height.meter * height.meter))
      : 0
    )
  }
}
