import SwiftUI

struct LabeledNumberField<Value, Format: ParseableFormatStyle>: View
where Format.FormatInput == Value, Format.FormatOutput == String {
  let title: String
  @Binding var value: Value
  let format: Format
  var placeholder = "0"
  var keyboardType: UIKeyboardType = .decimalPad

  var body: some View {
    LabeledContent(title) {
      TextField(placeholder, value: $value, format: format)
        .keyboardType(keyboardType)
        .multilineTextAlignment(.trailing)
    }
  }
}
