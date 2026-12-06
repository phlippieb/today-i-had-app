public enum ActivityLevel: Int, CaseIterable {
  case light, moderate, heavy
}

extension ActivityLevel: Identifiable {
  public var id: Self { self }
}
