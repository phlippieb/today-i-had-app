import SwiftUI

@main struct MyApp: App {
  @State private var store = Store()
  
  var body: some Scene {
    WindowGroup {
      NavigationView {
        HomeView()
          .navigationTitle("Today, I had")
          .environment(store)
      }
    }
  }
}
