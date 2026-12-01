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
        ForEach(store.meals.groupedByDate, id: \.day) { group in
          Section {
            ForEach(group.meals) { meal in
              NavigationLink {
                EditMealView(editing: meal)
              } label: {
                MealView(meal: meal)
              }
            }
            .onDelete { offsets in
              offsets
                .map { group.meals[$0] }
                .forEach { store.delete($0, manager: HealthKitManager()) }
            }
          } header: {
            Text(group.day.groupHeader)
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

private extension Array where Element == Meal {
  var groupedByDate: [(day: Date, meals: [Meal])] {
    Dictionary(grouping: self) {
      Calendar.current.startOfDay(for: $0.date)
    }
    .map {
      (
        day: $0.key,
        meals: $0.value.sorted {
          // oldest first in group
          $0.date < $1.date
        }
      )
    }
    .sorted {
      // newest group first
      $0.day > $1.day
    }
  }
}

private extension Date {
  var groupHeader: String {
    let calendar = Calendar.current
    let now = Date()
    
    if calendar.isDateInToday(self) { return "Today" }
    if calendar.isDateInYesterday(self) { return "Yesterday" }
    
    // Start of current week (Sunday by default in Gregorian/locale en_US)
    if let weekStart = calendar.dateInterval(of: .weekOfYear,for: now)?.start,
       self >= weekStart {
      return formatted(.dateTime.weekday(.wide)) // "Monday"
    }
    
    // Start of current year
    if let yearStart = calendar.dateInterval(of: .year, for: now)?.start,
       self >= yearStart {
      return formatted(.dateTime.weekday(.wide).day().month(.wide)) // "Monday 2 May"
    }
    
    return formatted(.dateTime.weekday(.wide).day().month(.wide).year()) // "Monday 2 May 2025"
  }
}
