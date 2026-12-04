import SwiftUI

@main
struct PowderyardApp: App {
    init() {
        ReviewLaunch.disableAnimationsIfNeeded()
        GeorgiaType.installBar()
    }

    var body: some Scene {
        WindowGroup {
            LaunchContent {
                ContentView()
            }
        }
    }
}
