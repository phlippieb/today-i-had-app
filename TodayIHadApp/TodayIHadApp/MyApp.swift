import SwiftUI

@main struct MyApp: App {
  @State private var store = Store()
  
  var body: some Scene {
    WindowGroup {
      NavigationStack {
        HomeView()
          .navigationTitle("Today, I had")
      }
      .environment(store)
    }
  }
}
