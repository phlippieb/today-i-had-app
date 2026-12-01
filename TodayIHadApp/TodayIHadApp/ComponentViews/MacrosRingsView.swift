import SwiftUI

struct MacrosRingsView: View {
  let macros: Macros
  let target: TargetMacros
  
  private var macroLegends: [(
    name: String,
    unit: String,
    amount: Double,
    target: ClosedRange<Double>
  )] {
    [
      (
        name: "Calories",
        unit: "kcal",
        amount: Double(macros.kcals),
        target: Double(target.lowerBound.kcals) ... Double(target.upperBound.kcals)
      ),
      (
        name: "Proteins",
        unit: "g",
        amount: Double(macros.protein),
        target: Double(target.lowerBound.protein) ... Double(target.upperBound.protein)
      ),
      (
        name: "Carbs",
        unit: "g",
        amount: Double(macros.carbs),
        target: Double(target.lowerBound.carbs) ... Double(target.upperBound.carbs)
      ),
      (
        name: "Fats",
        unit: "g",
        amount: Double(macros.fats),
        target: Double(target.lowerBound.fats) ... Double(target.upperBound.fats)
      ),
    ]
  }
  
  var body: some View {
    HStack {
      ZStack {
        ring(
          progress: Double(macros.kcals) / Double(target.lowerBound.kcals),
          color: .blue,
          size: 120
        )
        ring(
          progress: Double(macros.fats) / Double(target.lowerBound.fats),
          color: .blue,
          size: 94
        )
        ring(
          progress: Double(macros.carbs) / Double(target.lowerBound.carbs),
          color: .blue,
          size: 94
        )
        ring(
          progress: Double(macros.protein) / Double(target.lowerBound.protein),
          color: .blue,
          size: 68
        )
      }
      .frame(width: 120, height: 120)
      
      VStack(alignment: .leading, spacing: 10) {
        ForEach(macroLegends, id: \.name) { macro in
          legend(
            name: macro.name,
            unit: macro.unit,
            color: .blue,
            amount: macro.amount,
            target: macro.target
          )
        }
      }
    }
  }
  
  private func ring(
    progress: Double,
    color: Color,
    size: CGFloat
  ) -> some View {
    ZStack {
      Circle()
        .stroke(color.opacity(0.15), lineWidth: 9)
      
      Circle()
        .trim(from: 0, to: min(max(progress, 0), 1))
        .stroke(
          color,
          style: StrokeStyle(
            lineWidth: 9,
            lineCap: .round
          )
        )
        .rotationEffect(.degrees(-90))
    }
    .frame(width: size, height: size)
  }
  
  private func legend(
    name: String,
    unit: String,
    color: Color,
    amount: Double,
    target: ClosedRange<Double>,
  ) -> some View {
    VStack(alignment: .leading) {
      HStack {
        Circle()
          .fill(color)
          .frame(width: 8, height: 8)
        
        Text(name)
          .font(.caption)
      }
      
      Text(
        legendText(
          name: name,
          unit: unit,
          amount: amount,
          targetMin: target.lowerBound,
          targetMax: target.upperBound
        )
      )
        .font(.subheadline.monospacedDigit())
      
    }
  }
  
  private func legendText(
    name: String,
    unit: String,
    amount: Double,
    targetMin: Double,
    targetMax: Double
  ) -> String {
    let percent = (amount <= targetMin)
    ? amount / targetMin
    : (amount <= targetMax)
    ? 1
    : amount
    
    let displayedTarget = (amount <= targetMin)
    ? targetMin
    : targetMax
    
    return name + ": "
    + "\(percent.formatted(precision: 0))% "
    + "(\(amount.formatted(precision: 0)) / "
    + "\(displayedTarget) \(unit))"
  }
}
