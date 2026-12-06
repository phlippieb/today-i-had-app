public enum DietGoal: String, CaseIterable, Identifiable {
  case weightLoss, maintenance, muscleGain
  public var id: Self { self }
}
