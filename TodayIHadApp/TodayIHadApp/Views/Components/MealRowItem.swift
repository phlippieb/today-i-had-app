import SwiftUI
import Models

// TODO: Idea:
// Very compact, left-aligned layout:
// - Name, truncated if needed
// - Time only (no date; always clear from context)
// - For kcals/macros: maybe just pills in macro colors with percent of daily target text inside
// - Second line listing items: might not be needed

// TODO: when displaying these, do hide disclosure indicators (from navigation item type)

struct MealRowItem: View {
  let meal: Meal
  
  var body: some View {
    VStack(alignment: .leading) {
      HStack {
        Text(meal.name)
          .font(.headline)
        Spacer()
        Text(meal.date.formatted())
      }
      Text(meal.mealItems.map(\.name).joined(separator: ", "))
      LabeledContent("Total Calories (kcal)") {
        Text(meal.macrosTotal.calories.kcal.formatted(precision: 1))
      }
    }
  }
}
