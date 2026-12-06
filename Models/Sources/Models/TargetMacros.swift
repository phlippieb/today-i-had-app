import Foundation
internal import Overture

public struct TargetMacros {
  public typealias Bounds = ClosedRange<Double>
  
  let caloriesRange: TargetRange = .plusMinusPercent(0.05).minTolerance(100).floor(1200)
  let proteinsRange: TargetRange = .plusMinusPercent(0.1)
  let fatsRange: TargetRange = .plusMinusPercent(0.15)
  let carbsRange: TargetRange = .plusMinusPercent(0.1).floor(50)

  public var macros: Macros
  
  var calories: Bounds {
    caloriesRange.bounds(macros.calories.kcal)
  }
  var proteins: Bounds {
    proteinsRange.bounds(macros.proteins.gram)
  }
  var fats: Bounds {
    fatsRange.bounds(macros.fats.gram)
  }
  var carbs: Bounds {
    carbsRange.bounds(macros.carbs.gram)
  }
}

// MARK: - Per-Macro Range DSL

public struct TargetRange: Sendable {
  let bounds: @Sendable (Double) -> ClosedRange<Double>
}

public extension TargetRange {
  static func plusMinus(_ value: Double) -> Self {
    Self { target in
      (target - value)...(target + value)
    }
  }
  
  static func plusMinusPercent(_ percent: Double) -> Self {
    Self { target in
      with(target * percent) { tolerance in
        (target - tolerance)...(target + tolerance)
      }
    }
  }
  
  func minTolerance(_ min: Double) -> Self {
    Self { target in
      let original = self.bounds(target)
      let lower = Swift.min(target - original.lowerBound, min)
      let upper = Swift.min(original.upperBound - target, min)
      return (target - max(lower, min))...(target + max(upper, min))
    }
  }
  
  func floor(_ min: Double) -> Self {
    Self { target in
      let original = self.bounds(target)
      let adjustedLower = max(original.lowerBound, min)
      let shift = adjustedLower - original.lowerBound
      return (original.lowerBound + shift)...(original.upperBound + shift)
    }
  }
}
