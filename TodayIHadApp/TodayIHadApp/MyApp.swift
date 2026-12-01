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
        if !userDefaultsManager.get(.didRequestHealthKitAuthorization) {
          try await healthKitManager.requestAuthorization()
          userDefaultsManager.set(.didRequestHealthKitAuthorization, value: true)
        }
        try await store.loadFromHealthKit(healthKitManager)
      } catch {
        healthKitError = error
      }
    }
  }
}
