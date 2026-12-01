import SwiftUI

struct HomeView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    @Bindable var store = store
    Form {
      Section("Me") {
        LabeledNumberField(
          title: "Height (m)",
          value: $store.myPersonalHealthData.height,
          format: .number
        )
        LabeledNumberField(
          title: "Weight (kg)",
          value: $store.myPersonalHealthData.weight,
          format: .number
        )
        LabeledContent("BMI") {
          Text(store.myPersonalHealthData.bmi.formatted)
            .foregroundStyle(.secondary)
        }
      }
      
      Section("Daily targets") {
        Text("Calories (kcal)")
        LabeledNumberField(
          title: "Lower",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.kcals,
          format: .number,
          keyboardType: .numberPad
        )
        LabeledNumberField(
          title: "Upper",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.kcals,
          format: .number,
          keyboardType: .numberPad
        )
        
        Text("Protein (g)")
        LabeledNumberField(
          title: "Lower",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.protein,
          format: .number,
          keyboardType: .numberPad
        )
        LabeledNumberField(
          title: "Upper",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.protein,
          format: .number,
          keyboardType: .numberPad
        )
        
        Text("Carbs (g)")
        LabeledNumberField(
          title: "Lower",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.carbs,
          format: .number,
          keyboardType: .numberPad
        )
        LabeledNumberField(
          title: "Upper",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.carbs,
          format: .number,
          keyboardType: .numberPad
        )
        
        Text("Fats (g)")
        LabeledNumberField(
          title: "Lower",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.fats,
          format: .number,
          keyboardType: .numberPad
        )
        LabeledNumberField(
          title: "Upper",
          value: $store.myPersonalHealthData.targetMacros.lowerBound.fats,
          format: .number,
          keyboardType: .numberPad
        )
      }
    }
  }
}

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

private extension KilogramsPerSquareMeter {
  var formatted: String {
    "\(self.formatted(.number.precision(.fractionLength(1))))"
  }
}
