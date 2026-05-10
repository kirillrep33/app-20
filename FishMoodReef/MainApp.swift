import SwiftUI

@main
struct MainApp: App {
    var body: some Scene {
        WindowGroup {
            FishMoodRootView()
        }
    }
}

#Preview {
    MainTabShellView()
        .preferredColorScheme(nil)
}
