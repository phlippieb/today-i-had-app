import SwiftUI

/// Keyboard accessory with field navigation and a Done button.
///
/// Field order follows `Field.allCases`.
struct FormKeyboardToolbar<Field: Hashable & CaseIterable>: ToolbarContent {
  @FocusState.Binding var focused: Field?

  var body: some ToolbarContent {
    ToolbarItemGroup(placement: .keyboard) {
      Button {
        move(by: -1)
      } label: {
        Image(for: .focusPreviousField)
      }
      .disabled(!canMove(by: -1))

      Button {
        move(by: 1)
      } label: {
        Image(for: .focusNextField)
      }
      .disabled(!canMove(by: 1))

      Spacer()

      Button("Done") { focused = nil }
    }
  }

  private var fields: [Field] {
    Array(Field.allCases)
  }

  private var focusedIndex: Int? {
    guard let focused else { return nil }
    return fields.firstIndex(of: focused)
  }

  private func canMove(by offset: Int) -> Bool {
    guard let index = focusedIndex else { return false }
    return fields.indices.contains(index + offset)
  }

  private func move(by offset: Int) {
    guard canMove(by: offset), let index = focusedIndex else { return }
    focused = fields[index + offset]
  }
}

