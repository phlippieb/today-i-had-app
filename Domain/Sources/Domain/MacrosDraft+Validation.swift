import Models

public struct MacrosError: Error, Equatable, Sendable {
  public var fields: Set<Field>

  public enum Field: Hashable, Sendable {
    case calories, proteins, carbs, fats
  }

  public init(fields: Set<Field>) {
    self.fields = fields
  }
}

public extension MacrosDraft {
  func validatedMacros() -> Result<Macros, MacrosError> {
    var fields: Set<MacrosError.Field> = []

    if !isPositive(calories) {
      fields.insert(.calories)
    }
    if !isPositive(proteins) {
      fields.insert(.proteins)
    }
    if !isPositive(carbs) {
      fields.insert(.carbs)
    }
    if !isPositive(fats) {
      fields.insert(.fats)
    }

    guard fields.isEmpty,
          let calories, let proteins, let carbs, let fats
    else {
      return .failure(MacrosError(fields: fields))
    }

    return .success(
      Macros(
        calories: .kcal(calories),
        proteins: .gram(proteins),
        carbs: .gram(carbs),
        fats: .gram(fats)
      )
    )
  }
}

private func isPositive(_ value: Double?) -> Bool {
  guard let value else { return false }
  return value.isFinite && value > 0
}
