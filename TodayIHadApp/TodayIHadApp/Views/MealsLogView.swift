import SwiftUI

struct MealsLogView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    // TODO: Sorted by date
    
    if store.meals.isEmpty {
      NavigationLink {
        EditMealView()
      } label: {
        Text("No meals logged yet. Tap to add one.")
        
      }
      .navigationTitle("Meals log")
    } else {
      List {
        ForEach(store.meals) { meal in
          NavigationLink {
            EditMealView(editing: meal)
          } label: {
            MealView(meal: meal)
          }
        }
        .onDelete {
          store.meals.remove(atOffsets: $0)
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
