import Models
import Testing

@testable import Domain

@Suite("Macros draft validation")
struct MacrosDraftValidationTests {
  @Test("Complete positive values validate")
  func validDraft() {
    let draft = MacrosDraft(calories: 2000, proteins: 150, carbs: 200, fats: 60)

    guard case .success(let macros) = draft.validatedMacros() else {
      Issue.record("Expected validation to succeed")
      return
    }

    #expect(macros.calories.kcal == 2000)
    #expect(macros.proteins.gram == 150)
    #expect(macros.carbs.gram == 200)
    #expect(macros.fats.gram == 60)
  }

  @Test("An empty draft reports all fields")
  func emptyDraft() {
    expectFields(MacrosDraft(), [.calories, .proteins, .carbs, .fats])
  }

  @Test("Missing fields are reported individually")
  func partialDraft() {
    expectFields(
      MacrosDraft(calories: 2000, proteins: nil, carbs: 200, fats: nil),
      [.proteins, .fats]
    )
  }

  @Test("Zero and negative values are invalid")
  func nonPositive() {
    expectFields(
      MacrosDraft(calories: 0, proteins: -1, carbs: 0, fats: 1),
      [.calories, .proteins, .carbs]
    )
  }

  @Test("Non-finite values are invalid")
  func nonFinite() {
    expectFields(
      MacrosDraft(calories: .infinity, proteins: .nan, carbs: 200, fats: 60),
      [.calories, .proteins]
    )
  }
}

private func expectFields(
  _ draft: MacrosDraft,
  _ expected: Set<MacrosError.Field>
) {
  switch draft.validatedMacros() {
  case .success:
    Issue.record("Expected validation to fail")
  case .failure(let error):
    #expect(error.fields == expected)
  }
}
