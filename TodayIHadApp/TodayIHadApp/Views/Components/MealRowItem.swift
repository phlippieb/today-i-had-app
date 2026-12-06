import SwiftUI
import Models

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
