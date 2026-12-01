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
    }
    .toolbar {
      NavigationLink {
        ProfileView(profile: store.profile)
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
      .map { $0.totalMacros }
      .reduce(.unit) { $0.adding($1) }
  }
}
