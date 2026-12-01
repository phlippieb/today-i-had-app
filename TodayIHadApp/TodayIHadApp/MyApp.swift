import SwiftUI

@main struct MyApp: App {
  @State private var store = dummyStore
  @State private var healthKitError: Error?
  private let healthKitManager = HealthKitManager()
  private let userDefaultsManager = UserDefaultsManager()
  
  var body: some Scene {
    WindowGroup {
      NavigationStack {
        HomeView()
          .navigationTitle("Today, I had")
      }
      .environment(store)
      .onAppear(perform: setupAndSyncHealthKit)
      .alert(error: $healthKitError) {
        Button("OK") { healthKitError = nil }
      }
    }
  }
  
  private func setupAndSyncHealthKit() {
    Task {
      do {
        store.loadTargetMacros()
        if !userDefaultsManager.get(.didRequestHealthKitAuthorization_v1) {
          try await healthKitManager.requestAuthorization()
          userDefaultsManager.set(.didRequestHealthKitAuthorization_v1, value: true)
        }
        try await store.loadBodyMeasurements(healthKitManager)
        try await store.loadMeals(manager: healthKitManager)
      } catch {
        healthKitError = error
      }
    }
  }
}
