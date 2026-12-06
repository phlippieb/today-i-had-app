import Tagged

public struct BodyMeasurements {
  public var height: Height
  public var weight: Weight
  public var age: Int
  public var sex: Sex
  public var activityLevel: ActivityLevel
  
  public init(height: Height, weight: Weight, age: Int, sex: Sex, activityLevel: ActivityLevel) {
    self.height = height
    self.weight = weight
    self.age = age
    self.sex = sex
    self.activityLevel = activityLevel
  }
}

public enum Sex {
  case male, female, other
}
