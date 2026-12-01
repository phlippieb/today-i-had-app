import Foundation

// MARK: - Flags

final class UserDefaultsManager {
  enum Flag: String {
    case didRequestHealthKitAuthorization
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
