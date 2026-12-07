import SwiftUI

struct NumberFieldRow<Field: Hashable, Format: ParseableFormatStyle>: View
where Format.FormatInput == Double, Format.FormatOutput == String {
  let title: String
  var summary: String?
  var error: String?
  @Binding var value: Double?
  let field: Field
  @FocusState.Binding var focused: Field?
  let format: Format
  var keyboardType: UIKeyboardType = .decimalPad

  @State private var text: String = ""

  private var isEditing: Bool {
    focused == field
  }

  private var displayText: String {
    value.map { $0.formatted(format) } ?? ""
  }

  private var parseError: String? {
    guard isEditing else { return nil }
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, parsed(trimmed) == nil else { return nil }
    return "Enter a number."
  }

  init(
    title: String,
    summary: String? = nil,
    error: String? = nil,
    value: Binding<Double?>,
    field: Field,
    focused: FocusState<Field?>.Binding,
    format: Format,
    keyboardType: UIKeyboardType = .decimalPad
  ) {
    self.title = title
    self.summary = summary
    self.error = error
    self._value = value
    self.field = field
    self._focused = focused
    self.format = format
    self.keyboardType = keyboardType
  }

  /// Bridges a non-optional binding for rows where empty is not allowed.
  init(
    title: String,
    summary: String? = nil,
    error: String? = nil,
    value: Binding<Double>,
    field: Field,
    focused: FocusState<Field?>.Binding,
    format: Format,
    keyboardType: UIKeyboardType = .decimalPad
  ) {
    let optionalValue: Binding<Double?> = Binding(
      get: { value.wrappedValue },
      set: { newValue in
        if let newValue {
          value.wrappedValue = newValue
        }
      }
    )
    self.init(
      title: title,
      summary: summary,
      error: error,
      value: optionalValue,
      field: field,
      focused: focused,
      format: format,
      keyboardType: keyboardType
    )
  }

  var body: some View {
    EditableRow(
      title: title,
      summary: summary,
      error: parseError ?? error,
      field: field,
      focused: $focused
    ) {
      Text(displayText)
        .monospacedDigit()
    } editor: {
      TextField(title, text: $text)
        .keyboardType(keyboardType)
        .multilineTextAlignment(.trailing)
        .focused($focused, equals: field)
        .onChange(of: text) { _, newText in
          value = parsed(newText)
        }
        .onChange(of: value) { _, newValue in
          guard !isEditing else { return }
          text = newValue.map { $0.formatted(format) } ?? ""
        }
        .onChange(of: isEditing) { _, editing in
          guard !editing else { return }
          text = value.map { $0.formatted(format) } ?? ""
        }
        .onAppear {
          text = value.map { $0.formatted(format) } ?? ""
        }
    }
  }

  private func parsed(_ text: String) -> Double? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return nil }
    let normalized = trimmed.replacingOccurrences(of: ",", with: ".")
    guard let value = Double(normalized), value.isFinite else { return nil }
    return value
  }
}

// TODO: Idea: static getters for all known fields (age, ..., kcal, gram) with
// correct keyboard type and format
// would ensure consistency, but each one would be quite verbose here
