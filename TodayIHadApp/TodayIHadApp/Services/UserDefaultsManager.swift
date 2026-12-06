import Foundation
import Models

final class UserDefaultsManager {
  var userDefaults: UserDefaults = .standard
}

// MARK: - Flags

extension UserDefaultsManager {
  private enum FlagKey: String {
    /// Increment version when health kit auth request changes.
    /// Latest change: Added HKObjectType.correlationType(forIdentifier: .food)
    case didRequestHealthKitAuthorization_v1
  }
  
  var didRequestHealthKitAuthorization: Bool {
    get {
      userDefaults.bool(forKey: FlagKey.didRequestHealthKitAuthorization_v1.rawValue)
    } set {
      userDefaults.set(newValue, forKey: FlagKey.didRequestHealthKitAuthorization_v1.rawValue)
    }
  }
}

// MARK: - Macro Targets

extension UserDefaultsManager {
  private enum TargetMacroKey: String {
    case caloriesTargetMin, caloriesTargetMax
    case proteinsTargetMin, proteinsTargetMax
    case carbsTargetMin, carbsTargetMax
    case fatsTargetMin, fatsTargetMax
  }
  
  var targetMacros: TargetMacros? {
    get {
      guard let lowerBound, let upperBound else { return nil }
      return .init(lowerBound: lowerBound, upperBound: upperBound)
    } set {
      lowerBound = newValue?.lowerBound
      upperBound = newValue?.upperBound
    }
  }
  
  private var lowerBound: Macros? {
    get {
      guard
        let calories = get(.caloriesTargetMin),
        let proteins = get(.proteinsTargetMin),
        let carbs = get(.carbsTargetMin),
        let fats = get(.fatsTargetMin) else {
        return nil
      }
      return .init(
        calories: .kcal(calories),
        proteins: .gram(proteins),
        carbs: .gram(carbs),
        fats: .gram(fats)
      )
    } set {
      set(.caloriesTargetMin, value: newValue?.calories.kcal ?? 0)
      set(.proteinsTargetMin, value: newValue?.proteins.gram ?? 0)
      set(.carbsTargetMin, value: newValue?.carbs.gram ?? 0)
      set(.fatsTargetMin, value: newValue?.fats.gram ?? 0)
    }
  }
  
  private var upperBound: Macros? {
    get {
      guard
        let calories = get(.caloriesTargetMax),
        let proteins = get(.proteinsTargetMax),
        let carbs = get(.carbsTargetMax),
        let fats = get(.fatsTargetMax) else {
        return nil
      }
      return .init(
        calories: .kcal(calories),
        proteins: .gram(proteins),
        carbs: .gram(carbs),
        fats: .gram(fats)
      )
    } set {
      set(.caloriesTargetMax, value: newValue?.calories.kcal ?? 0)
      set(.proteinsTargetMax, value: newValue?.proteins.gram ?? 0)
      set(.carbsTargetMax, value: newValue?.carbs.gram ?? 0)
      set(.fatsTargetMax, value: newValue?.fats.gram ?? 0)
    }
  }
  
  private func get(_ targetMacro: TargetMacroKey) -> Double? {
    UserDefaults.standard.double(forKey: targetMacro.rawValue).nonZero
  }
  
  private func set(_ targetMacro: TargetMacroKey, value: Double) {
    UserDefaults.standard.set(value, forKey: targetMacro.rawValue)
  }
}

// MARK: - ActivityLevel

extension UserDefaultsManager {
  private static let activityLevelKey = "activityLevel"
  
  var activityLevel: ActivityLevel? {
    get {
      .init(
        rawValue: userDefaults.integer(
          forKey: Self.activityLevelKey
        )
      )
    } set {
      userDefaults.set(newValue?.rawValue, forKey: Self.activityLevelKey)
    }
  }
}

private extension Double {
  var nonZero: Double? {
    self == 0 ? nil : self
  }
}
