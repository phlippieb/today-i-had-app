import SwiftUI
import Models
import struct Health.Health
import Domain

struct ProfileView: View {
  @Environment(Store.self) private var store
  @Environment(\.dismiss) private var dismiss
  
  @State var bodyMeasurements: BodyMeasurements
  @State var targetMacros: TargetMacros
  @State private var healthKitError: Error?
  @State private var useSuggestedTargetMacros: Bool = true
  @State private var didLoadInitialMode = false
  
  private enum Field: CaseIterable, Hashable {
    case age, height, weight, sex
    case calories, proteins, fats, carbs
  }
  
  @FocusState private var focused: Field?

  private var suggestedTargetMacros: TargetMacros {
    suggestedTargets(for: bodyMeasurements, goal: bodyMeasurements.dietGoal).macros
  }
  
  var body: some View {
    Form {
      aboutMeSection()
      infoSection()
      targetMacrosSection()
      buttonsSection()
    }
    .listSectionSpacing(.custom(32))
    .navigationTitle("Profile")
    .toolbar {
      Button("Save", action: onSave)
    }
    .toolbar {
      FormKeyboardToolbar(focused: $focused)
    }
    .onAppear(perform: loadInitialMode)
    .onChange(of: useSuggestedTargetMacros) { _, isSuggested in
      guard didLoadInitialMode else { return }
      if !isSuggested {
        targetMacros = suggestedTargetMacros
      }
    }
    .alert(error: $healthKitError) {
      Button("OK") { healthKitError = nil }
    }
  }
  
  private func aboutMeSection() -> some View {
    Section {
      NumberFieldRow(
        title: "Age",
        value: $bodyMeasurements.age,
        field: Field.age,
        focused: $focused,
        format: .number,
        keyboardType: .numberPad,
      )
      NumberFieldRow(
        title: "Height (m)",
        value: $bodyMeasurements.height.meter,
        field: Field.height,
        focused: $focused,
        format: .number.precision(.fractionLength(2)),
      )
      NumberFieldRow(
        title: "Weight (kg)",
        value: $bodyMeasurements.weight.kilogram,
        field: Field.weight,
        focused: $focused,
        format: .number.precision(.fractionLength(2)),
      )
      Picker("Sex", selection: $bodyMeasurements.sex) {
        ForEach(Sex.allCases) { sex in
          Text(sex.title).tag(sex)
        }
      }
      Picker("Activity Level", selection: $bodyMeasurements.activityLevel) {
        ForEach(ActivityLevel.allCases) { level in
          Text(level.title).tag(level)
        }
      }
      Picker("Diet Goal", selection: $bodyMeasurements.dietGoal) {
        ForEach(DietGoal.allCases) { goal in
          Text(goal.title).tag(goal)
        }
      }
    } header: {
      HStack {
        Image(systemName: "scalemass")
        Text("About Me")
      }
    }
  }
  
  private func infoSection() -> some View {
    Section {
      LabeledContent("BMI") {
        Text(bodyMeasurements.bmi.formatted(precision: 1))
          .foregroundStyle(.secondary)
      }
      LabeledContent("BMR (kcal)") {
        Text(
          basalMetabolicRate(for: bodyMeasurements).kcal.formatted(precision: 0)
        )
      }
      LabeledContent("TDEE (kcal)") {
        Text(
          totalDailyEnergyExpenditure(for: bodyMeasurements).kcal.formatted(precision: 0)
        )
      }
    } header: {
      HStack {
        Image(systemName: "info.circle")
        Text("Info")
      }
    } footer: {
      Text(
        "Basal metabolic rate (BMR) is an estimate of how many calories you burn per day at "
        + "your baseline, based on your height, weight, age, and sex.\n"
        + "Total daily energy expenditure (TDEE) is an estimate of how many calories you burn per "
        + "day at your activity level.")
    }
  }
  
  private func targetMacrosSection() -> some View {
    Section {
      LabeledContent("Use suggested") {
        Toggle.init("", isOn: $useSuggestedTargetMacros)
      }
      if useSuggestedTargetMacros {
        targetMacrosSuggestedRows()
      } else {
        targetMacrosCustomRows()
      }
    } header: {
      HStack {
        Image(systemName: "target")
        Text("Macro Targets")
      }
    } footer: {
      if useSuggestedTargetMacros {
        Text("Targets for each macro are suggested using your TDEE and Diet Goal.")
      } else {
        Text("Specify your targets for each macro. Ranges are computed automatically.")
      }
    }
  }
  
  private func targetMacrosSuggestedRows() -> some View {
    let suggested = suggestedTargetMacros
    return Group {
      LabeledContent("Calories (kcal)") {
        Text(
          suggested.calories.lowerBound.formatted(precision: 0) + "-"
          + suggested.calories.upperBound.formatted(precision: 0)
        )
        .foregroundStyle(.secondary)
      }
      LabeledContent("Proteins (g)") {
        Text(
          suggested.proteins.lowerBound.formatted(precision: 0) + "-"
          + suggested.proteins.upperBound.formatted(precision: 0)
        )
        .foregroundStyle(.secondary)
      }
      LabeledContent("Fats (g)") {
        Text(
          suggested.fats.lowerBound.formatted(precision: 0) + "-"
          + suggested.fats.upperBound.formatted(precision: 0),
        )
        .foregroundStyle(.secondary)
      }
      LabeledContent("Carbs (g)") {
        Text(
          suggested.carbs.lowerBound.formatted(precision: 0) + "-"
          + suggested.carbs.upperBound.formatted(precision: 0),
        )
        .foregroundStyle(.secondary)
      }
    }
  }
  
  private func targetMacrosCustomRows() -> some View {
    Group {
      NumberFieldRow(
        title: "Calories (kcal)",
        summary: "Calories Range (kcal): "
        + targetMacros.calories.lowerBound.formatted(precision: 0) + "-"
        + targetMacros.calories.upperBound.formatted(precision: 0),
        value: $targetMacros.macros.calories.kcal,
        field: Field.calories,
        focused: $focused,
        format: .number.precision(.fractionLength(0)),
        keyboardType: .numberPad,
      )
      NumberFieldRow(
        title: "Proteins (g)",
        summary: "Proteins Range (g): "
        + targetMacros.proteins.lowerBound.formatted(precision: 0) + "-"
        + targetMacros.proteins.upperBound.formatted(precision: 0),
        value: $targetMacros.macros.proteins.gram,
        field: Field.proteins,
        focused: $focused,
        format: .number.precision(.fractionLength(1)),
        keyboardType: .decimalPad,
      )
      NumberFieldRow(
        title: "Fats (g)",
        summary: "Fats Range (g): "
        + targetMacros.fats.lowerBound.formatted(precision: 0) + "-"
        + targetMacros.fats.upperBound.formatted(precision: 0),
        value: $targetMacros.macros.fats.gram,
        field: Field.fats,
        focused: $focused,
        format: .number.precision(.fractionLength(1)),
        keyboardType: .decimalPad,
      )
      NumberFieldRow(
        title: "Carbs (g)",
        summary: "Carbs Range (g)"
        + targetMacros.carbs.lowerBound.formatted(precision: 0) + "-"
        + targetMacros.carbs.upperBound.formatted(precision: 0),
        value: $targetMacros.macros.carbs.gram,
        field: Field.carbs,
        focused: $focused,
        format: .number.precision(.fractionLength(1)),
        keyboardType: .decimalPad,
      )
    }
  }
  
  private func buttonsSection() -> some View {
    Section {
      Button {
        onRequestHealthKitAuthorization()
      } label: {
        CardLabel(
          title: UserDefaultsManager().didRequestHealthKitAuthorization
          ? "Re-authorize HealthKit"
          : "Authorize HealthKit",
          systemImage: "heart"
        )
      }
    } header: {
      HStack {
        Image(systemName: "heart")
        Text("HealthKit")
      }
    } footer: {
      Text("Your personal and meal data is backed by Apple HealthKit. Authorise HealthKit to use the app.")
    }
  }
  
  private func onRequestHealthKitAuthorization() {
    Task {
      do {
        try await Health.live.authorization.request()
      } catch {
        healthKitError = error
      }
    }
  }
  
  private func loadInitialMode() {
    guard !didLoadInitialMode else { return }

    switch store.targetMacrosMode {
    case .suggested:
      useSuggestedTargetMacros = true
      targetMacros = suggestedTargetMacros
    case .custom(let macros):
      useSuggestedTargetMacros = false
      targetMacros = .init(macros: macros)
    }

    didLoadInitialMode = true
  }

  private func onSave() {
    if useSuggestedTargetMacros {
      store.save(.suggested)
    } else {
      store.save(.custom(targetMacros.macros))
    }
    
    Task {
      await store.save(bodyMeasurements)
    }
    dismiss()
  }
}

private extension ActivityLevel {
  var title: String {
    switch self {
    case .sedentary: "Sedentary"
    case .light: "Light"
    case .moderate: "Moderate"
    case .heavy: "Heavy"
    case .extreme: "Extreme"
    }
  }
}

private extension Sex {
  var title: String {
    switch self {
    case .female: "Female"
    case .male: "Male"
    case .other: "Other"
    }
  }
}

private extension DietGoal {
  var title: String {
    switch self {
    case .weightLoss: "Weight Loss"
    case .maintenance: "Maintenance"
    case .muscleGain: "Muscle Gain"
    }
  }
}
