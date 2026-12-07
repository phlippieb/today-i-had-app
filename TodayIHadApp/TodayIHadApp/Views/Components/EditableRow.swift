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
    field: Field,
    focused: FocusState<Field?>.Binding,
    @ViewBuilder value: @escaping () -> Value,
    @ViewBuilder editor: @escaping () -> Editor
  ) {
    self.title = title
    self.summary = summary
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
    }
  }
}

// MARK: - NumberFieldRow

struct NumberFieldRow<Field: Hashable, Format: ParseableFormatStyle>: View
where Format.FormatInput == Double, Format.FormatOutput == String {
  let title: String
  var summary: String?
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

  init(
    title: String,
    summary: String? = nil,
    value: Binding<Double?>,
    field: Field,
    focused: FocusState<Field?>.Binding,
    format: Format,
    keyboardType: UIKeyboardType = .decimalPad
  ) {
    self.title = title
    self.summary = summary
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

// MARK: - TextFieldRow

struct TextFieldRow<Field: Hashable>: View {
  let title: String
  let field: Field
  @FocusState.Binding var focused: Field?
  @Binding var text: String
  var placeholder = ""
  var keyboardType: UIKeyboardType = .default
  var textContentType: UITextContentType?
  var submitLabel: SubmitLabel = .done

  var body: some View {
    EditableRow(title: title, field: field, focused: $focused) {
      Text(text.isEmpty ? placeholder : text)
        .foregroundStyle(text.isEmpty ? .secondary : .primary)
        .lineLimit(1)
        .truncationMode(.tail)
    } editor: {
      TextField(title, text: $text)
        .keyboardType(keyboardType)
        .textContentType(textContentType)
        .submitLabel(submitLabel)
        .multilineTextAlignment(.trailing)
        .focused($focused, equals: field)
        .onSubmit { focused = nil }
    }
  }
}

// MARK: - FormKeyboardToolbar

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
        Image(systemName: "chevron.up")
      }
      .disabled(!canMove(by: -1))

      Button {
        move(by: 1)
      } label: {
        Image(systemName: "chevron.down")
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
