import SwiftUI
import Models
import struct Health.Health
import Domain

// TODO: for measurements, an indicator of whether it is synced from HK
// maybe also a last updated date/time/minutes ago

// TODO: Bug: now, tapping the Age or Height fields doesn't focus anything. Weight still works, and can still
// use keyboard toolbar to go up.


struct ProfileView: View {
  @Environment(Store.self) private var store
  @Environment(\.dismiss) private var dismiss

  @State private var measurements: MeasurementsDraft
  @State private var customMacros = MacrosDraft()
  @State private var healthKitError: Error?
  @State private var useSuggestedTargetMacros: Bool = true
  @State private var didLoadInitialMode = false
  @State private var hasAttemptedSave = false

  private enum Field: CaseIterable, Hashable {
    case age, height, weight, sex
    case calories, proteins, fats, carbs
  }

  @FocusState private var focused: Field?

  init(measurements: MeasurementsDraft) {
    _measurements = State(initialValue: measurements)
  }

  private var measurementsValidation: Result<BodyMeasurements, MeasurementsError> {
    measurements.validatedMeasurements()
  }

  private var validMeasurements: BodyMeasurements? {
    try? measurementsValidation.get()
  }

  private var customMacrosValidation: Result<Macros, MacrosError> {
    customMacros.validatedMacros()
  }

  private var customTargetMacros: TargetMacros? {
    if case .success(let macros) = customMacrosValidation { .init(macros: macros) } else { nil }
  }

  private var suggestedTargetMacros: TargetMacros? {
    validMeasurements.map { suggestedTargets(for: $0, goal: $0.dietGoal).macros }
  }

  var body: some View {
    Form {
      aboutMeSection()
      targetMacrosSection()
      buttonsSection()
      infoSection()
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
      guard didLoadInitialMode, !isSuggested else { return }
      if let macros = suggestedTargetMacros?.macros {
        customMacros = MacrosDraft(
          calories: macros.calories.kcal,
          proteins: macros.proteins.gram,
          carbs: macros.carbs.gram,
          fats: macros.fats.gram
        )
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
        error: measurementError(.age),
        value: $measurements.age,
        field: Field.age,
        focused: $focused,
        format: .number,
        keyboardType: .numberPad,
      )
      NumberFieldRow(
        title: "Height (m)",
        error: measurementError(.height),
        value: heightBinding,
        field: Field.height,
        focused: $focused,
        format: .number.precision(.fractionLength(2)),
      )
      NumberFieldRow(
        title: "Weight (kg)",
        error: measurementError(.weight),
        value: weightBinding,
        field: Field.weight,
        focused: $focused,
        format: .number.precision(.fractionLength(2)),
      )
      Picker("Sex", selection: $measurements.sex) {
        ForEach(Sex.allCases) { sex in
          Text(sex.title).tag(Optional(sex))
        }
      }
      if let error = measurementError(.sex) {
        Text(error)
          .font(.footnote)
          .foregroundStyle(.red)
      }
      Picker("Activity Level", selection: $measurements.activityLevel) {
        ForEach(ActivityLevel.allCases) { level in
          Text(level.title).tag(level)
        }
      }
      Picker("Diet Goal", selection: $measurements.dietGoal) {
        ForEach(DietGoal.allCases) { goal in
          Text(goal.title).tag(goal)
        }
      }
    } header: {
      HStack {
        Image(for: .measurements)
        Text("About Me")
      }
    }
  }

  @ViewBuilder
  private func infoSection() -> some View {
    if let bodyMeasurements = validMeasurements {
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
          Image(for: .info)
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
  }

  private func targetMacrosSection() -> some View {
    Section {
      LabeledContent("Use suggested") {
        Toggle.init("", isOn: $useSuggestedTargetMacros)
      }
      .disabled(validMeasurements == nil)
      if useSuggestedTargetMacros {
        targetMacrosSuggestedRows()
      } else {
        targetMacrosCustomRows()
      }
    } header: {
      HStack {
        Image(for: .targets)
        Text("Macro Targets")
      }
    } footer: {
      if validMeasurements == nil {
        Text("Complete \(invalidMeasurementTitles.joinedList()) to configure macro targets.")
      } else if useSuggestedTargetMacros {
        Text("Targets for each macro are suggested using your TDEE and Diet Goal.")
      } else {
        Text("Specify your targets for each macro. Ranges are computed automatically.")
      }
    }
  }

  @ViewBuilder
  private func targetMacrosSuggestedRows() -> some View {
    if let suggested = suggestedTargetMacros {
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
        summary: rangeSummary("Calories Range (kcal)", macro: customTargetMacros?.calories, precision: 0),
        error: macroError(.calories),
        value: $customMacros.calories,
        field: Field.calories,
        focused: $focused,
        format: .number.precision(.fractionLength(0)),
        keyboardType: .numberPad,
      )
      NumberFieldRow(
        title: "Proteins (g)",
        summary: rangeSummary("Proteins Range (g)", macro: customTargetMacros?.proteins, precision: 0),
        error: macroError(.proteins),
        value: $customMacros.proteins,
        field: Field.proteins,
        focused: $focused,
        format: .number.precision(.fractionLength(1)),
        keyboardType: .decimalPad,
      )
      NumberFieldRow(
        title: "Fats (g)",
        summary: rangeSummary("Fats Range (g)", macro: customTargetMacros?.fats, precision: 0),
        error: macroError(.fats),
        value: $customMacros.fats,
        field: Field.fats,
        focused: $focused,
        format: .number.precision(.fractionLength(1)),
        keyboardType: .decimalPad,
      )
      NumberFieldRow(
        title: "Carbs (g)",
        summary: rangeSummary("Carbs Range (g)", macro: customTargetMacros?.carbs, precision: 0),
        error: macroError(.carbs),
        value: $customMacros.carbs,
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
          usecase: .healthKit
        )
      }
    } header: {
      HStack {
        Image(for: .healthKit)
        Text("HealthKit")
      }
    } footer: {
      // TODO: Better text;
      // - if authorised, confirmation that you have authorised + you can authorise again if somethin aint right
      // - else, you haven't authed yet + why we need it
      // maybe not a card view? but a l/r - l = auth status, r = button text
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
    case .custom(let macros):
      useSuggestedTargetMacros = false
      customMacros = MacrosDraft(
        calories: macros.calories.kcal,
        proteins: macros.proteins.gram,
        carbs: macros.carbs.gram,
        fats: macros.fats.gram
      )
    }

    didLoadInitialMode = true
  }

  private func onSave() {
    hasAttemptedSave = true

    guard case .success(let bodyMeasurements) = measurementsValidation else { return }

    let mode: Store.TargetMacrosMode
    if useSuggestedTargetMacros {
      mode = .suggested
    } else {
      guard case .success(let macros) = customMacrosValidation else { return }
      mode = .custom(macros)
    }

    store.save(mode)

    Task {
      await store.save(bodyMeasurements)
    }
    dismiss()
  }
}

// MARK: - Field bindings

private extension ProfileView {
  var heightBinding: Binding<Double?> {
    Binding(
      get: { measurements.height?.meter },
      set: { measurements.height = $0.map { .meter($0) } }
    )
  }

  var weightBinding: Binding<Double?> {
    Binding(
      get: { measurements.weight?.kilogram },
      set: { measurements.weight = $0.map { .kilogram($0) } }
    )
  }
}

// MARK: - Validation messages

private extension ProfileView {
  var measurementIssues: [MeasurementsError.Field: MeasurementsError.Issue] {
    if case .failure(let error) = measurementsValidation { error.issues } else { [:] }
  }

  func measurementError(_ field: MeasurementsError.Field) -> String? {
    guard hasAttemptedSave, let issue = measurementIssues[field] else { return nil }
    switch (field, issue) {
    case (.height, .missing): return "Height is required."
    case (.height, .outOfRange): return "Height must be between " + rangeText(MeasurementsDraft.heightRange, precision: 2) + " m."
    case (.weight, .missing): return "Weight is required."
    case (.weight, .outOfRange): return "Weight must be between " + rangeText(MeasurementsDraft.weightRange, precision: 0) + " kg."
    case (.age, .missing): return "Age is required."
    case (.age, .outOfRange): return "Age must be between " + rangeText(MeasurementsDraft.ageRange, precision: 0) + "."
    case (.sex, _): return "Sex is required."
    }
  }

  func macroError(_ field: MacrosError.Field) -> String? {
    guard hasAttemptedSave,
          case .failure(let error) = customMacrosValidation,
          error.fields.contains(field) else {
      return nil
    }
    switch field {
    case .calories: return "Calories must be greater than 0."
    case .proteins: return "Proteins must be greater than 0."
    case .carbs: return "Carbs must be greater than 0."
    case .fats: return "Fats must be greater than 0."
    }
  }

  var invalidMeasurementTitles: [String] {
    let order: [MeasurementsError.Field] = [.height, .weight, .age, .sex]
    return order.compactMap { field in
      guard measurementIssues[field] != nil else { return nil }
      switch field {
      case .height: return "height"
      case .weight: return "weight"
      case .age: return "age"
      case .sex: return "sex"
      }
    }
  }

  func rangeSummary(
    _ title: String,
    macro: ClosedRange<Double>?,
    precision: Int
  ) -> String? {
    guard let macro else { return nil }
    return title + ": "
    + macro.lowerBound.formatted(precision: precision) + "-"
    + macro.upperBound.formatted(precision: precision)
  }

  func rangeText(_ range: ClosedRange<Double>, precision: Int) -> String {
    range.lowerBound.formatted(precision: precision) + " and "
    + range.upperBound.formatted(precision: precision)
  }
}

private extension Array where Element == String {
  func joinedList() -> String {
    switch count {
    case 0: ""
    case 1: self[0]
    default: dropLast().joined(separator: ", ") + " and " + self[count - 1]
    }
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
