import SwiftUI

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
