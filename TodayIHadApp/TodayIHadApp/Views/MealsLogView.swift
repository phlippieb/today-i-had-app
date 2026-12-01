import SwiftUI

struct MealsLogView: View {
  let meals: [Meal]
  
  var body: some View {
    // TODO: Sorted by date
    
    if meals.isEmpty {
      Text("No meals logged yet.")
        .navigationTitle("Meals log")
    } else {
      List {
        ForEach(meals) { meal in
          NavigationLink {
            EditMealView(editing: meal)
          } label: {
            MealView(meal: meal)
          }
        }
      }
      .navigationTitle("Meals log")
    }
  }
}

private struct MealView: View {
  let meal: Meal
  
  var body: some View {
    VStack(alignment: .leading) {
      Text(meal.name)
        .font(.headline)
      Spacer()
      MacrosSummaryView(macros: meal.totalMacros)
    }
  }
}
