import Foundation
import Models

final class UserDefaultsManager {
  var userDefaults: UserDefaults = .standard
}

// MARK: - Flags

extension UserDefaultsManager {
  private enum FlagKey: String {
    /// Increment version when health kit auth request changes.
    /// Latest change: Added dateOfBirth, biologicalSex
    case didRequestHealthKitAuthorization_v2
    case useSuggestedTargetMacros
  }
  
  var didRequestHealthKitAuthorization: Bool {
    get {
      userDefaults.bool(forKey: FlagKey.didRequestHealthKitAuthorization_v2.rawValue)
    } set {
      userDefaults.set(newValue, forKey: FlagKey.didRequestHealthKitAuthorization_v2.rawValue)
    }
  }
  
  var useSuggestedTargetMacros: Bool {
    get {
      userDefaults.bool(forKey: FlagKey.useSuggestedTargetMacros.rawValue)
    } set {
      userDefaults.set(newValue, forKey: FlagKey.useSuggestedTargetMacros.rawValue)
    }
  }
}

// MARK: - Macro Targets

extension UserDefaultsManager {
  private enum TargetMacroKey: String {
    case caloriesTarget
    case proteinsTarget
    case carbsTarget
    case fatsTarget
  }
  
  var targetMacros: Macros? {
    get {
      guard
        let calories = get(.caloriesTarget),
        let proteins = get(.proteinsTarget),
        let carbs = get(.carbsTarget),
        let fats = get(.fatsTarget) else {
        return nil
      }
      return .init(
        calories: .kcal(calories),
        proteins: .gram(proteins),
        carbs: .gram(carbs),
        fats: .gram(fats)
      )
    } set {
      set(.caloriesTarget, value: newValue?.calories.kcal ?? 0)
      set(.proteinsTarget, value: newValue?.proteins.gram ?? 0)
      set(.carbsTarget, value: newValue?.carbs.gram ?? 0)
      set(.fatsTarget, value: newValue?.fats.gram ?? 0)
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

// MARK: - DietGoal

extension UserDefaultsManager {
  private static let dietGoalKey = "dietGoal"

  var dietGoal: DietGoal? {
    get {
      guard let raw = userDefaults.string(forKey: Self.dietGoalKey) else { return nil }
      return DietGoal(rawValue: raw)
    } set {
      userDefaults.set(newValue?.rawValue, forKey: Self.dietGoalKey)
    }
  }
}

private extension Double {
  var nonZero: Double? {
    self == 0 ? nil : self
  }
}
