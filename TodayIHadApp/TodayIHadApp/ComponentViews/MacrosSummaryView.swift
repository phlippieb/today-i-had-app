import SwiftUI

struct MacrosSummaryView: View {
  let macros: Macros
  
  var body: some View {
    LabeledContent("Calories") {
      Text("\(macros.kcals) kcal")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Protein") {
      Text("\(macros.protein) g")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Carbs") {
      Text("\(macros.carbs) g")
        .foregroundStyle(.secondary)
    }
    
    LabeledContent("Fats") {
      Text("\(macros.fats) g")
        .foregroundStyle(.secondary)
    }
  }
}
