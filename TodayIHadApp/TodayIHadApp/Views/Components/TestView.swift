import SwiftUI

struct TestView: View {
  @State var myText = "Tap to edit"
  @FocusState private var isEditing: Bool
  
  var body: some View {
    Form {
      Section {
        LabeledContent("Some value") {
          if !isEditing {
            Button(action: onTap) { Text(myText) }
          }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                TextField("Edit value", text: $myText)
                    .focused($isEditing)
            }
        }
      }
    }
  }
  
  func onTap() {
    isEditing = true
  }
}

#Preview {
  TestView()
}
