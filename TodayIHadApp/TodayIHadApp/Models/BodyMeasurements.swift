typealias Meters = Double
typealias Kilograms = Double
typealias KilogramsPerSquareMeter = Double

//struct Profile {
//  var bodyMeasurements: BodyMeasurements
//  var targetMacros: TargetMacros
//}

struct BodyMeasurements {
  var height: Meters
  var weight: Kilograms
  var activityLevel: ActivityLevel
}

enum ActivityLevel {
  case light, moderate, heavy
}

struct TargetMacros {
  var lowerBound: Macros
  var upperBound: Macros
}

extension BodyMeasurements {
  var bmi: KilogramsPerSquareMeter {
    guard height > 0 else { return 0 }
    return weight / (height * height)
  }
  
  var suggestedTargetMacros: TargetMacros {
    .suggested(for: weight, activityLevel: activityLevel)
  }
}

extension TargetMacros {
  static func suggested(for weight: Kilograms, activityLevel: ActivityLevel) -> TargetMacros {
    let kcals = switch activityLevel {
    case .light: 25 * weight ... 30 * weight
    case .moderate: 30 * weight ... 35 * weight
    case .heavy: 35 * weight ... 40 * weight
    }
    let kcalsMid = (kcals.upperBound - kcals.lowerBound)/2
    
    let proteins = switch activityLevel {
    case .light: 0.8 * weight ... 1.2 * weight
    case .moderate: 1.2 * weight ... 2 * weight
    case .heavy: 2 * weight ... 2.5 * weight
    }
    let proteinsMid = (proteins.upperBound - proteins.lowerBound)/2
    
    let fats = 0.2 * proteinsMid ... 0.35 * proteinsMid
    
    let carbs = (
        kcalsMid - 4 * proteinsMid - 9 * fats.upperBound
    ) / 4 ... (
        kcalsMid - 4 * proteinsMid - 9 * fats.lowerBound
    ) / 4
    
    return .init(
      lowerBound: .init(
        kcals: Int(kcals.lowerBound),
        protein: Int(proteins.lowerBound),
        carbs: Int(carbs.lowerBound),
        fats: Int(fats.lowerBound)
      ),
      upperBound: .init(
        kcals: Int(kcals.upperBound),
        protein: Int(proteins.upperBound),
        carbs: Int(carbs.upperBound),
        fats: Int(fats.upperBound)
      )
    )
  }
}
