import Foundation

// MARK: - Flags

final class UserDefaultsManager {
  enum Flag: String {
    /// Increment version when health kit auth request changes.
    /// Latest change: Added HKObjectType.correlationType(forIdentifier: .food)
    case didRequestHealthKitAuthorization_v1
  }
  
  func get(_ flag: Flag) -> Bool {
    UserDefaults.standard.bool(forKey: flag.rawValue)
  }
  
  func set(_ flag: Flag, value: Bool) {
    UserDefaults.standard.set(value, forKey: flag.rawValue)
  }
}

// MARK: Numeric Values

extension UserDefaultsManager {
  enum TargetMacro: String {
    case caloriesTargetMin, caloriesTargetMax
    case proteinsTargetMin, proteinsTargetMax
    case carbsTargetMin, carbsTargetMax
    case fatsTargetMin, fatsTargetMax
  }
  
  func get(_ targetMacro: TargetMacro) -> Int {
    UserDefaults.standard.integer(forKey: targetMacro.rawValue)
  }
  
  func set(_ targetMacro: TargetMacro, value: Int) {
    UserDefaults.standard.set(value, forKey: targetMacro.rawValue)
  }
}

// MARK: ActivityLevel

extension UserDefaultsManager {
  enum ActivityLevelKey: String {
    case activityLevel
  }
  
  func get(_ activityLevel: ActivityLevelKey) -> ActivityLevel? {
    let rawValue = UserDefaults.standard.integer(forKey: activityLevel.rawValue)
    return ActivityLevel(rawValue: rawValue)
  }
  
  func set(_ activityLevel: ActivityLevelKey, value: ActivityLevel) {
    UserDefaults.standard.set(value.rawValue, forKey: activityLevel.rawValue)
  }
}
