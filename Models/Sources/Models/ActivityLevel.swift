public enum ActivityLevel: Int, CaseIterable {
  case sedentary, light, moderate, heavy, extreme
}

extension ActivityLevel: Identifiable {
  public var id: Self { self }
}
