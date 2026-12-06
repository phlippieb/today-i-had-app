import Foundation

extension Date {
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

