import Tagged

public typealias Meters = Tagged<BodyMeasurements, Double>
public typealias Kilograms = Tagged<BodyMeasurements, Double>
public typealias KilogramsPerSquareMeter = Tagged<BodyMeasurements, Double>

public struct BodyMeasurements {
  public var height: Meters
  public var weight: Kilograms
  public var age: Int
  public var sex: Sex
  public var activityLevel: ActivityLevel
}

public enum Sex {
  case male, female, other
}
