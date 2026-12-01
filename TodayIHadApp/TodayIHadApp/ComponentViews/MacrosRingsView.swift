import SwiftUI

struct MacrosRingsView: View {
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
        amount: Double(macros.kcals),
        target: Double(target.lowerBound.kcals) ... Double(target.upperBound.kcals),
        color: .blue
      ),
      (
        name: "Proteins",
        unit: "g",
        amount: Double(macros.protein),
        target: Double(target.lowerBound.protein) ... Double(target.upperBound.protein),
        color: .green
      ),
      (
        name: "Carbs",
        unit: "g",
        amount: Double(macros.carbs),
        target: Double(target.lowerBound.carbs) ... Double(target.upperBound.carbs),
        color: .yellow
      ),
      (
        name: "Fats",
        unit: "g",
        amount: Double(macros.fats),
        target: Double(target.lowerBound.fats) ... Double(target.upperBound.fats),
        color: .red
      ),
    ]
  }
  
  let columns = [
      GridItem(.flexible(), alignment: .top),
      GridItem(.flexible(), alignment: .top)
  ]
  
  private let ringLineWidth: CGFloat = 24
  private let ringGap: CGFloat = 8
  private var ringSizeDecrement: CGFloat { ringLineWidth*2 + ringGap }
  
  var body: some View {
    VStack(spacing: 16) {
      GeometryReader { geometry in
        ZStack {
          ForEach(0...3, id: \.self) {
            ring(infoIndex: $0, geometrySize: geometry.size.width - ringLineWidth)
          }
        }
        .frame(
          width: geometry.size.width,
          height: geometry.size.width
        )
      }
      .aspectRatio(1, contentMode: .fit)
      
      LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
          ForEach(macroInfo, id: \.name) { info in
              legend(info)
                  .frame(maxWidth: .infinity, alignment: .leading)
          }
      }
      .frame(maxWidth: .infinity)
    }
  }
  
  private func ring(infoIndex: Int, geometrySize: CGFloat) -> some View {
    ring(
      info: macroInfo[infoIndex],
      size: geometrySize - (CGFloat(infoIndex) * ringSizeDecrement)
    )
  }
  
  private func ring(
    info: MacroInfo,
    size: CGFloat
  ) -> some View {
    ZStack {
      Circle()
        .stroke(info.color.opacity(0.15), lineWidth: ringLineWidth)
      
      Circle()
        .trim(from: 0, to: min(max(progress(info), 0), 1))
        .stroke(
          info.color,
          style: StrokeStyle(
            lineWidth: ringLineWidth,
            lineCap: .round
          )
        )
        .rotationEffect(.degrees(-90))
    }
    .frame(width: size, height: size)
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
    + "(\(info.amount.formatted(precision: 0)) / "
    + "\(displayedTarget) \(info.unit))"
  }
  
  private func progress(_ info: MacroInfo) -> Double {
    (info.amount <= info.target.lowerBound)
    ? info.amount / info.target.lowerBound
    : (info.amount <= info.target.upperBound)
    ? 1
    : info.amount
  }
}
