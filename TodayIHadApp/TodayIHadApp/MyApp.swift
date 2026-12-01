import SwiftUI

private extension Date {
  static func at(hour: Int) -> Date {
    withTime(hour: hour, of: Date())
  }
  
  static func yesterday(at hour: Int) -> Date {
    guard let date = Calendar.current.date(byAdding: .day, value: -1, to: Date()) else {
      return Date()
    }
    return withTime(hour: hour, of: date)
  }
  
  static func thisWeek(at hour: Int) -> Date {
    let calendar = Calendar.current
    let now = Date()
    guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start else {
      return Date()
    }
    var date = weekStart
    while calendar.isDateInToday(date) || calendar.isDateInYesterday(date) {
      guard let next = calendar.date(byAdding: .day, value: 1, to: date), next <= now else { break }
      date = next
    }
    return withTime(hour: hour, of: date)
  }
  
  static func earlierThisYear(at hour: Int) -> Date {
    let calendar = Calendar.current
    let now = Date()
    guard
      let yearStart = calendar.dateInterval(of: .year, for: now)?.start,
      let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start,
      yearStart < weekStart
    else {
      return Date()
    }
    let days = calendar.dateComponents([.day], from: yearStart, to: weekStart).day ?? 0
    let date = calendar.date(byAdding: .day, value: max(1, days / 2), to: yearStart) ?? yearStart
    return withTime(hour: hour, of: date)
  }
  
  static func year(_ year: Int, month: Int, day: Int, at hour: Int) -> Date {
    date(year: year, month: month, day: day, at: hour)
  }
  
  private static func date(year: Int, month: Int, day: Int, at hour: Int) -> Date {
    let components = DateComponents(year: year, month: month, day: day, hour: hour)
    return Calendar.current.date(from: components) ?? Date()
  }
  
  private static func withTime(hour: Int, of date: Date) -> Date {
    var components = Calendar.current.dateComponents([.year, .month, .day], from: date)
    components.hour = hour
    return Calendar.current.date(from: components) ?? date
  }
}

@main struct MyApp: App {
  @State private var store = Store(
    meals: [
      Meal(
        name: "Breakfast",
        date: .at(hour: 8),
        mealItems: [
          MealItem(name: "Oats", macros: .init(kcals: 150, protein: 5, carbs: 27, fats: 3)),
          MealItem(name: "Milk", macros: .init(kcals: 60, protein: 3, carbs: 3, fats: 3)),
        ]
      ),
      Meal(
        name: "Lunch",
        date: .at(hour: 12),
        mealItems: [
          MealItem(name: "Chicken", macros: .init(kcals: 165, protein: 31, carbs: 0, fats: 4)),
          MealItem(name: "Rice", macros: .init(kcals: 130, protein: 3, carbs: 28, fats: 0)),
        ]
      ),
      Meal(
        name: "Dinner",
        date: .yesterday(at: 19),
        mealItems: [
          MealItem(name: "Salmon", macros: .init(kcals: 208, protein: 22, carbs: 0, fats: 13)),
          MealItem(name: "Potatoes", macros: .init(kcals: 130, protein: 3, carbs: 29, fats: 0)),
        ]
      ),
      Meal(
        name: "Weekend brunch",
        date: .thisWeek(at: 10),
        mealItems: [
          MealItem(name: "Eggs", macros: .init(kcals: 140, protein: 12, carbs: 1, fats: 10)),
          MealItem(name: "Toast", macros: .init(kcals: 110, protein: 4, carbs: 20, fats: 1)),
        ]
      ),
      Meal(
        name: "Spring lunch",
        date: .earlierThisYear(at: 13),
        mealItems: [
          MealItem(name: "Pasta", macros: .init(kcals: 180, protein: 6, carbs: 35, fats: 2)),
          MealItem(name: "Salad", macros: .init(kcals: 50, protein: 2, carbs: 8, fats: 1)),
        ]
      ),
      Meal(
        name: "Old favourite",
        date: .year(2025, month: 5, day: 2, at: 18),
        mealItems: [
          MealItem(name: "Burger", macros: .init(kcals: 250, protein: 20, carbs: 25, fats: 10)),
          MealItem(name: "Fries", macros: .init(kcals: 180, protein: 2, carbs: 24, fats: 8)),
        ]
      ),
    ]
  )
  
  var body: some Scene {
    WindowGroup {
      NavigationStack {
        HomeView()
          .navigationTitle("Today, I had")
      }
      .environment(store)
    }
  }
}
