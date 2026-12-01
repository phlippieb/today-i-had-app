typealias Meters = Double
typealias Kilograms = Double
typealias KilogramsPerSquareMeter = Double

struct PersonalHealthData {
  var height: Meters
  var weight: Kilograms
  var targetMacros: TargetMacros
}

struct TargetMacros {
  var lowerBound: Macros
  var upperBound: Macros
}

extension PersonalHealthData {
  var bmi: KilogramsPerSquareMeter {
    guard height > 0 else { return 0 }
    return weight / (height * height)
  }
}
