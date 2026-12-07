public struct MacrosDraft {
  /// kcal
  public var calories: Double?
  /// grams
  public var proteins: Double?
  /// grams
  public var carbs: Double?
  /// grams
  public var fats: Double?

  public init(
    calories: Double? = nil,
    proteins: Double? = nil,
    carbs: Double? = nil,
    fats: Double? = nil
  ) {
    self.calories = calories
    self.proteins = proteins
    self.carbs = carbs
    self.fats = fats
  }
}
