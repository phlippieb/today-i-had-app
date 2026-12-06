import Tagged

public struct BodyMeasurements {
  public var height: Height
  public var weight: Weight
  public var age: Double // TODO: Convert to Int?
  public var sex: Sex
  public var activityLevel: ActivityLevel
  public var dietGoal: DietGoal = .maintenance
  
  public init(
    height: Height,
    weight: Weight,
    age: Double,
    sex: Sex,
    activityLevel: ActivityLevel,
    dietGoal: DietGoal
  ) {
    self.height = height
    self.weight = weight
    self.age = age
    self.sex = sex
    self.activityLevel = activityLevel
    self.dietGoal = dietGoal
  }
}

public enum Sex: CaseIterable, Identifiable {
  case male, female, other
  public var id: Self { self }
}
