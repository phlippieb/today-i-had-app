import SwiftUI

/// A palette of SFSymbols used in the app, mapped to use cases
enum Symbol: String {
  static func `for`(_ usecase: Usecase) -> Self {
    switch usecase {
    case .focusPreviousField: .chevron_up
    case .focusNextField: .chevron_down
    case .macros: .chart_pie_fill
    case .mealsList: .book_closed
    case .mealItemsList: .list_dash
    case .info: .info_circle
    case .measurements: .scalemass
    case .targets: .target
    case .healthKit: .heart
    case .delete: .trash
    case .add: .plus_circle
    case .profile: .person_crop_circle
    case .profileIncomplete: .person_crop_circle_badge_exclamationmark
    }
  }
  
  case chevron_up = "chevron.up"
  case chevron_down = "chevron.down"
  case chart_pie_fill = "chart.pie.fill"
  case list_dash =  "list.dash"
  case book_closed = "book.closed"
  case info_circle = "info.circle"
  case scalemass = "scalemass"
  case target = "target"
  case heart = "heart"
  case trash = "trash"
  case plus_circle = "plus.circle"
  case person_crop_circle = "person.crop.circle"
  case person_crop_circle_badge_exclamationmark = "person.crop.circle.badge.exclamationmark"
}

extension Symbol {
  enum Usecase {
    case focusPreviousField
    case focusNextField
    case macros
    case mealsList
    case mealItemsList
    case info
    case measurements
    case targets
    case healthKit
    case delete
    case add
    case profile
    case profileIncomplete
  }
}

extension Image {
  init(for usecase: Symbol.Usecase) {
    self.init(symbol: .for(usecase))
  }
  init(symbol: Symbol) {
    self.init(systemName: symbol.rawValue)
  }
}
