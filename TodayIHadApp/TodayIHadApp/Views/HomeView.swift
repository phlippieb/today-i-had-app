import SwiftUI
import Models

struct HomeView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    @Bindable var store = store
    Form {
      Section {
        MacrosLinesView(
          macros: store.todaysMacros,
          target: .init(macros: store.targetMacros)
        )
      }
      
      Section {
        ForEach(store.meals.filter {
          Calendar.current.isDateInToday($0.date)
        }) { meal in
          NavigationLink {
            EditMealView(editing: meal)
          } label: {
            MealRowItem(meal: meal)
          }
        }
        NavigationLink {
          EditMealView()
        } label: {
          CardLabel(title: "Add meal", systemImage: "plus")
            .foregroundStyle(.tint)
        }
      } header: {
        HStack {
          Image(systemName: "sun.min")
          Text("Today's Meals")
        }
      }
      
      Section {
        NavigationLink {
          MealsLogView()
        } label: {
          CardLabel(title: "All Meals", systemImage: "list.bullet")
            .foregroundStyle(.tint)
        }
      }
    }
    .toolbar {
      NavigationLink {
        ProfileView(
          bodyMeasurements: store.bodyMeasurements,
          targetMacros: .init(macros: store.targetMacros)
        )
      } label: {
        Text("Profile")
      }
    }
  }
}

private extension Store {
  var todaysMacros: Macros {
    meals
      .filter { Calendar.current.isDateInToday($0.date) }
      .map { $0.macrosTotal }
      .reduce(.zero) { $0 + $1 }
  }
}
