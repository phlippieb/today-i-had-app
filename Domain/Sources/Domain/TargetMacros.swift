import Models

// MARK: Standard Target Bounds

extension TargetMacros {
  public typealias Bounds = ClosedRange<Double>
  
  static let caloriesRange: TargetRange = .plusMinusPercent(0.05).minTolerance(100).floor(1200)
  static let proteinsRange: TargetRange = .plusMinusPercent(0.1)
  static let fatsRange: TargetRange = .plusMinusPercent(0.15)
  static let carbsRange: TargetRange = .plusMinusPercent(0.1).floor(50)
  
  public var calories: Bounds {
    Self.caloriesRange.bounds(macros.calories.kcal)
  }
  public var proteins: Bounds {
    Self.proteinsRange.bounds(macros.proteins.gram)
  }
  public var fats: Bounds {
    Self.fatsRange.bounds(macros.fats.gram)
  }
  public var carbs: Bounds {
    Self.carbsRange.bounds(macros.carbs.gram)
  }
}

// MARK: - Per-Macro Range DSL

struct TargetRange: Sendable {
  let bounds: @Sendable (Double) -> ClosedRange<Double>
}

extension TargetRange {
  static func plusMinus(_ value: Double) -> Self {
    Self { target in
      (target - value)...(target + value)
    }
  }
  
  static func plusMinusPercent(_ percent: Double) -> Self {
    Self { target in
      let tolerance = target * percent
      let min = target - tolerance
      let max = target + tolerance
      return min...(max > min ? max : min+1)
    }
  }
  
  func minTolerance(_ min: Double) -> Self {
    Self { target in
      let original = self.bounds(target)
      let lower = Swift.min(target - original.lowerBound, min)
      let upper = Swift.min(original.upperBound - target, min)
      let lowerBound = target - max(lower, min)
      let upperBound = target + max(upper, min)
      return lowerBound...(upperBound > lowerBound ? upperBound : lowerBound + 1)
    }
  }
  
  func floor(_ min: Double) -> Self {
    Self { target in
      let original = self.bounds(target)
      let adjustedLower = max(original.lowerBound, min)
      let shift = adjustedLower - original.lowerBound
      let min = original.lowerBound + shift
      let max = original.upperBound + shift
      return min...(max > min ? max : min+1)
    }
  }
}
