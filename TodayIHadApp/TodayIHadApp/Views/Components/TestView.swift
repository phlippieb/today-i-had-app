import SwiftUI

struct TestView: View {
  @State var value1 = "\(Date())"
  @State var isEditing = false
  @Namespace private var namespace
  
  var body: some View {
    Form {
      Section {
        MyTextField(title: "Value 1", text: $value1)
      }
    }
  }
}

struct MyTextField: View {
  let title: String
  let text: Binding<String>
  @FocusState var isEditing
  @State private var isEditingForced = false
  
  var body: some View {
    VStack(alignment: .leading) {
      HStack {
        titleText()
        Spacer()
        Button {
          isEditingForced = true
          isEditing = true
        } label: {
          Text(text.wrappedValue)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .trailing)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .opacity(isEditing ? 0 : 1)
      }
      if isEditingForced {
        Spacer()
        textFieldView()
          .opacity(isEditing ? 1 : 0)
      }
    }
    .toolbar {
      ToolbarItemGroup(placement: .keyboard) {
        Spacer()
        Button("Done") { isEditingForced = false }
      }
    }
  }
  
  private func titleText() -> some View {
    Text(title)
      .font(.headline)
      .frame(minHeight: 44, alignment: .leading)
  }
  
  private func textFieldView() -> some View {
    TextField(title, text: text)
      .focused($isEditing)
  }
}
