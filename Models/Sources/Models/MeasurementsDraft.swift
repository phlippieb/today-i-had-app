public struct MeasurementsDraft {
  public var height: Height?
  public var weight: Weight?
  public var age: Double?
  public var sex: Sex?
  public var activityLevel: ActivityLevel
  public var dietGoal: DietGoal

  public init(
    height: Height? = nil,
    weight: Weight? = nil,
    age: Double? = nil,
    sex: Sex? = nil,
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
