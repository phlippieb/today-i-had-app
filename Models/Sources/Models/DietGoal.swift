public enum DietGoal: CaseIterable, Identifiable {
  case weightLoss, maintenance, muscleGain
  public var id: Self { self }
}
