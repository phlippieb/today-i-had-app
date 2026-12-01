import SwiftUI

struct HomeView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    @Bindable var store = store
    Form {
      Section {
        MacrosSummaryView(macros: store.todaysMacros)
        
        NavigationLink {
          EditMealView()
        } label: {
          CardLabel(title: "Add meal", systemImage: "plus")
            .foregroundStyle(.tint)
        }
        NavigationLink {
          MealsLogView()
        } label: {
          CardLabel(title: "Meal log", systemImage: "list.bullet")
            .foregroundStyle(.tint)
        }
      }
      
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
          Text(store.myPersonalHealthData.bmi.formatted(precision: 1))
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
          value: $store.myPersonalHealthData.targetMacros.upperBound.protein,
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
          value: $store.myPersonalHealthData.targetMacros.upperBound.carbs,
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
          value: $store.myPersonalHealthData.targetMacros.upperBound.fats,
          format: .number,
          keyboardType: .numberPad
        )
      }
    }
  }
}

private extension Store {
  var todaysMacros: Macros {
    meals
      .filter { Calendar.current.isDateInToday($0.date) }
      .map { $0.totalMacros }
      .reduce(.unit) { $0.adding($1) }
  }
}
