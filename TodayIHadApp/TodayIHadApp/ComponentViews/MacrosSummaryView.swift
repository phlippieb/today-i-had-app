import SwiftUI
import Models

struct MacrosSummaryView: View {
  let macros: Macros
  
  var body: some View {
    LabeledContent("Calories") {
      Text("\(macros.calories.kcal) kcal")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Protein") {
      Text("\(macros.proteins.gram) g")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Carbs") {
      Text("\(macros.carbs.gram) g")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Fats") {
      Text("\(macros.fats.gram) g")
        .foregroundStyle(.secondary)
    }
  }
}
