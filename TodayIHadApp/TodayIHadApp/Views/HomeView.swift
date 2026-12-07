import SwiftUI
import Models
import Domain

struct HomeView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    @Bindable var store = store
    Form {
      Section {
        if let target = store.targetMacros {
          MacrosLinesView(
            macros: store.todaysMacros,
            target: target
          )
        } else if store.isLoadingMeasurements {
          ProgressView()
            .frame(maxWidth: .infinity, alignment: .center)
        } else {
          NavigationLink {
            ProfileView(measurements: store.measurementsDraft)
          } label: {
            CardLabel(
              title: "Complete your profile to see targets",
              usecase: .profileIncomplete
            )
            .foregroundStyle(.tint)
          }
        }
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
          CardLabel(title: "Add meal", usecase: .add)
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
          CardLabel(title: "All Meals", usecase: .mealsList)
            .foregroundStyle(.tint)
        }
      }
    }
    .toolbar {
      NavigationLink {
        ProfileView(measurements: store.measurementsDraft)
      } label: {
        if let _ = try? store.measurementsDraft.validatedMeasurements().get(),
           let _ = store.targetMacros {
          Image(for: .profile)
        } else {
          Image(for: .profileIncomplete)
        }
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
