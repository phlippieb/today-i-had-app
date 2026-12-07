import SwiftUI
import Models
import Domain

// TODO: Bug: Looks weird for very low progress - value line not masked to background track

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
      let p = max(progress(info), 0)
      let step: CGFloat = 12

      ZStack(alignment: .leading) {
        if p <= 1 {
          Capsule()
            .fill(info.color.opacity(0.15))

          Capsule()
            .fill(info.color)
            .frame(width: geometry.size.width * min(p, 1))
        } else {
          let completed = min(Int(floor(p + 0.0001)), 10)
          let fraction = p - Double(completed)
          let hasPartial = fraction > 0.0001
          let backgroundCount = hasPartial ? completed : max(completed - 1, 1)

          ForEach(0..<backgroundCount, id: \.self) { level in
            Capsule()
              .fill(info.color.mix(with: .black, by: min(Double(level) * 0.2, 0.8)))
              .frame(width: max(geometry.size.width - CGFloat(level) * step, 0))
          }

          let progressLevel = backgroundCount
          let progressFraction = hasPartial ? fraction : 1.0
          let progressMaxWidth = max(geometry.size.width - CGFloat(progressLevel) * step, 0)

          Capsule()
            .fill(info.color.mix(with: .black, by: min(Double(progressLevel) * 0.2, 0.8)))
            .frame(width: progressMaxWidth * min(CGFloat(progressFraction), 1))
        }
      }
    }
    .frame(height: lineThickness)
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
    
//    return ""
//    + "\((percent * 100).formatted(precision: 0))% "
//    + "(\(info.amount.formatted(precision: 1)) / "
//    + "\(displayedTarget.formatted(precision: 1)) \(info.unit))"
    
    return ""
    + info.amount.formatted(precision: 1)
    + " of "
    + displayedTarget.formatted(precision: 1)
    + info.unit
    + " ("
    + (percent * 100).formatted(precision: 0)
    + "%)"
  }
  
  private func progress(_ info: MacroInfo) -> Double {
    (info.amount <= info.target.lowerBound)
    ? info.amount / info.target.lowerBound
    : (info.amount <= info.target.upperBound)
    ? 1
    : info.amount / info.target.upperBound
  }
}

// TODO: Extract progress calc to Domain
