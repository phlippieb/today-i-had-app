import SwiftUI

/// Usage:
///
///   private enum Field: Hashable, CaseIterable {
///     case name, height, weight
///   }
///
///   @FocusState private var focused: Field?
///
///   Form {
///     TextFieldRow(title: "Name", field: .name, focused: $focused, text: $name)
///     NumberFieldRow(
///       title: "Height",
///       field: .height,
///       focused: $focused,
///       value: $height,
///       format: .number.precision(.fractionLength(2))
///     )
///   }
///   .toolbar { FormKeyboardToolbar(focused: $focused) }

// MARK: - EditableRow

/// A form row with a tappable value that swaps in an editor while focused.
struct EditableRow<Field: Hashable, Value: View, Editor: View>: View {
  let title: String
  var summary: String?
  var error: String?
  let field: Field
  @FocusState.Binding var focused: Field?

  private let value: () -> Value
  private let editor: () -> Editor

  private var isEditing: Bool {
    focused == field
  }

  init(
    title: String,
    summary: String? = nil,
    error: String? = nil,
    field: Field,
    focused: FocusState<Field?>.Binding,
    @ViewBuilder value: @escaping () -> Value,
    @ViewBuilder editor: @escaping () -> Editor
  ) {
    self.title = title
    self.summary = summary
    self.error = error
    self.field = field
    self._focused = focused
    self.value = value
    self.editor = editor
  }

  var body: some View {
    VStack(alignment: .leading) {
      HStack(spacing: 12) {
        Text(title)
          .frame(minHeight: 44, alignment: .leading)
        ZStack(alignment: .trailing) {
          editor()
            .frame(maxWidth: .infinity, alignment: .trailing)
            .opacity(isEditing ? 1 : 0)
            .allowsHitTesting(isEditing)
          
          value()
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .trailing)
            .contentShape(.rect)
            .onTapGesture { focused = field }
            .opacity(isEditing ? 0 : 1)
            .allowsHitTesting(!isEditing)
            .accessibilityAddTraits(.isButton)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)}
      if let summary {
        Text(summary)
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
      if let error {
        Text(error)
          .font(.footnote)
          .foregroundStyle(.red)
      }
    }
  }
}
