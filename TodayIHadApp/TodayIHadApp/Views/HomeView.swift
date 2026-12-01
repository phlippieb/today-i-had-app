import SwiftUI

struct HomeView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    @Bindable var store = store
    Form {
      Section("Me") {
        LabeledContent("Height (m)") {
          TextField(
            "0",
            value: $store.myPersonalHealthData.height,
            format: .number
          )
          .keyboardType(.decimalPad)
          .multilineTextAlignment(.trailing)
        }
        LabeledContent("Weight (kg)") {
          TextField(
            "0",
            value: $store.myPersonalHealthData.weight,
            format: .number
          )
          .keyboardType(.decimalPad)
          .multilineTextAlignment(.trailing)
        }
        LabeledContent("BMI") {
          Text(store.myPersonalHealthData.bmi.formatted)
            .foregroundStyle(.secondary)
        }
      }
      
      Section("Daily targets") {
        Text("Calories (kcal)")
        LabeledContent("Lower") {
          TextField(
            "0",
            value: $store.myPersonalHealthData.targetMacros.lowerBound.kcals,
            format: .number
          )
          .keyboardType(.numberPad)
          .multilineTextAlignment(.trailing)
        }
        
      }
    }
  }
}

private extension KilogramsPerSquareMeter {
  var formatted: String {
    "\(self.formatted(.number.precision(.fractionLength(1))))"
  }
}
