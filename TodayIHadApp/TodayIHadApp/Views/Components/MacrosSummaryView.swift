import SwiftUI
import Models

struct MacrosSummaryView: View {
  let macros: Macros
  
  var body: some View {
    LabeledContent("Calories") {
      Text("\(macros.calories.kcal.formatted(precision: 1)) kcal")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Protein") {
      Text("\(macros.proteins.gram.formatted(precision: 1)) g")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Carbs") {
      Text("\(macros.carbs.gram.formatted(precision: 1)) g")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Fats") {
      Text("\(macros.fats.gram.formatted(precision: 1)) g")
        .foregroundStyle(.secondary)
    }
  }
}
