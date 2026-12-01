import SwiftUI

struct EditMealItemView: View {
  // TODO: WIP: Only Add mode for now; add Edit mode
  
  @State private var name: String = ""
  @State private var macros: Macros = .unit
  
  var body: some View {
    Form {
      Section {
        TextField(text: $name) {
          Text("Item name")
        }
      }
      
      Section {
        LabeledNumberField(title: "Calories (kcal)", value: $macros.kcals, format: .number)
        LabeledNumberField(title: "Protein (g)", value: $macros.protein, format: .number)
        LabeledNumberField(title: "Carbs (g)", value: $macros.carbs, format: .number)
        LabeledNumberField(title: "Fats (g", value: $macros.fats, format: .number)
      }
    }
    .navigationTitle("Add Meal Item")
  }
}
