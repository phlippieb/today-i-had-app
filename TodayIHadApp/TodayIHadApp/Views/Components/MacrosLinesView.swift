import SwiftUI
import Models
import Domain

struct MacrosLinesView: View {
  private typealias MacroInfo = (
    name: String,
    unit: String,
    amount: Double,
    target: ClosedRange<Double>,
    color: Color
  )
  
  let macros: Macros
  let target: TargetMacros
  
  private var macroInfo: [MacroInfo] {
    [
      (
        name: "Calories",
        unit: "kcal",
        amount: macros.calories.kcal,
        target: target.calories,
        color: .blue
      ),
      (
        name: "Proteins",
        unit: "g",
        amount: macros.proteins.gram,
        target: target.proteins,
        color: .green
      ),
      (
        name: "Carbs",
        unit: "g",
        amount: macros.carbs.gram,
        target: target.carbs,
        color: .yellow
      ),
      (
        name: "Fats",
        unit: "g",
        amount: macros.fats.gram,
        target: target.fats,
        color: .red
      ),
    ]
  }
  
  private let lineThickness: CGFloat = 24
  
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      ForEach(macroInfo, id: \.name) { info in
        VStack(alignment: .leading, spacing: 8) {
          legend(info)
          bar(info)
        }
      }
    }
  }
  
  private func bar(_ info: MacroInfo) -> some View {
    GeometryReader { geometry in
      let p = progress(info)
      let isOverTarget = p > 1
      ZStack(alignment: .leading) {
        Capsule()
          .fill(isOverTarget ? info.color : info.color.opacity(0.15))

        Capsule()
          .fill(isOverTarget ? info.color.mix(with: .black, by: 0.24) : info.color)
          .frame(width: geometry.size.width * barProgressWidth(for: p))
      }
    }
    .frame(height: lineThickness)
  }

  private func barProgressWidth(for progress: Double) -> CGFloat {
    let clamped = max(progress, 0)
    guard clamped > 1 else { return min(clamped, 1) }
    let fraction = clamped.truncatingRemainder(dividingBy: 1)
    // e.g. 125% -> 25%, 222% -> 22%; exact multiples (200%) show full width.
    return fraction == 0 ? 1 : CGFloat(fraction)
  }
  
  private func legend(_ info: MacroInfo) -> some View {
    VStack(alignment: .leading) {
      HStack {
        Circle()
          .fill(info.color)
          .frame(width: 8, height: 8)
        
        Text(info.name)
          .font(.caption)
      }
      
      Text(legendText(info))
        .font(.subheadline.monospacedDigit())
    }
  }
  
  private func legendText(_ info: MacroInfo) -> String {
    let percent = progress(info)
    
    let displayedTarget = (info.amount <= info.target.lowerBound)
    ? info.target.lowerBound
    : info.target.upperBound
    
    return ""
    + "\((percent * 100).formatted(precision: 0))% "
    + "(\(info.amount.formatted(precision: 1)) / "
    + "\(displayedTarget.formatted(precision: 1)) \(info.unit))"
  }
  
  private func progress(_ info: MacroInfo) -> Double {
    (info.amount <= info.target.lowerBound)
    ? info.amount / info.target.lowerBound
    : (info.amount <= info.target.upperBound)
    ? 1
    : info.amount / info.target.upperBound
  }
}
