import SwiftUI

struct ProfileView: View {
  @Environment(Store.self) private var store
  
  var body: some View {
    @Bindable var store = store
    
    Form {
      Section("Body Measurements") {
        NumericStepper(value: $store.profile.height, kind: .height)
        NumericStepper(value: $store.profile.weight, kind: .weight)
        LabeledContent("BMI") {
          Text(store.profile.bmi.formatted(precision: 1))
            .foregroundStyle(.secondary)
        }
      }
      
      Section("Calories Daily Target") {
        NumericStepper(
          value: $store.profile.targetMacros.lowerBound.kcals.toDouble,
          kind: .kcal(.lower)
        )
        NumericStepper(
          value: $store.profile.targetMacros.upperBound.kcals.toDouble,
          kind: .kcal(.upper)
        )
      }
      
      Section("Protein Daily Target") {
        NumericStepper(
          value: $store.profile.targetMacros.lowerBound.protein.toDouble,
          kind: .proteins(.lower)
        )
        NumericStepper(
          value: $store.profile.targetMacros.upperBound.protein.toDouble,
          kind: .proteins(.upper)
        )
      }
      
      Section("Carbs Daily Target") {
        NumericStepper(
          value: $store.profile.targetMacros.lowerBound.carbs.toDouble,
          kind: .carbs(.lower)
        )
        NumericStepper(
          value: $store.profile.targetMacros.upperBound.carbs.toDouble,
          kind: .carbs(.upper)
        )
      }
      
      Section("Fats Daily Target") {
        NumericStepper(
          value: $store.profile.targetMacros.lowerBound.fats.toDouble,
          kind: .fats(.lower)
        )
        NumericStepper(
          value: $store.profile.targetMacros.upperBound.fats.toDouble,
          kind: .fats(.upper)
        )
      }
    }
    .navigationTitle("Profile")
  }
}

private struct NumericStepper: View {
  enum Kind {
    case height, weight, kcal(RangeBound), proteins(RangeBound), carbs(RangeBound), fats(RangeBound)
  }
  
  enum RangeBound {
    case lower, upper
  }
  
  let value: Binding<Double>
  let kind: Kind

  var body: some View {
    Stepper(
      kind.label(value.wrappedValue),
      value: value,
      in: kind.range(),
      step: kind.step()
    )
  }
}

private extension NumericStepper.Kind {
  func label(_ value: Double) -> String {
    labelPrefix() + "\(value) " + labelUnit()
  }
  
  private func labelPrefix() -> String {
    switch self {
    case .height: "Height: "
    case .weight: "Weight: "
    case .kcal(.lower), .proteins(.lower), .carbs(.lower), .fats(.lower): "Lower: "
    case .kcal(.upper), .proteins(.upper), .carbs(.upper), .fats(.upper): "Upper: "
    }
  }
  
  private func labelUnit() -> String {
    switch self {
    case .height: "m"
    case .weight: "kg"
    case .kcal: "kcal"
    default: "g"
    }
  }
  
  func range() -> ClosedRange<Double> {
    switch self {
    case .height: 0...2.5
    case .weight: 0...300
    case .kcal: 0...9000
    case .proteins: 0...1000
    case .carbs: 0...1000
    case .fats: 0...1000
    }
  }
  
  func step() -> Double {
    switch self {
    case .height: 0.01
    case .weight: 0.1
    case .kcal: 10
    default: 1
    }
  }
}

private extension Binding<Int> {
  var toDouble: Binding<Double> {
    .init {
      Double(self.wrappedValue)
    } set: {
      self.wrappedValue = Int($0)
    }
  }
}
