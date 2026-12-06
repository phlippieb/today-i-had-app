import SwiftUI
import struct Health.Health

@main struct MyApp: App {
  @State private var store = Store()
  @State private var healthKitError: Error?
//  private let healthKitManager = HealthKitManager()
  private let userDefaultsManager = UserDefaultsManager()
  
  var body: some Scene {
    WindowGroup {
      NavigationStack {
        TestView()
//        HomeView()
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
        if !userDefaultsManager.didRequestHealthKitAuthorization {
          try await Health.live.authorization.request()
          userDefaultsManager.didRequestHealthKitAuthorization = true
        }
        try await store.loadBodyMeasurements()
        try await store.loadMeals()
      } catch {
        healthKitError = error
      }
    }
  }
}
