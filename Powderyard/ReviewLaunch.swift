import Foundation
#if os(iOS)
import UIKit
#endif

/// Live screenshot driver: `-ReviewScreen today|log|goals` (plus extra cover keys).
/// Read `ReviewLaunch.screen` once, after onboarding is done, and open that
/// screen. Keep this file; the navigation it drives belongs to the app.
enum ReviewLaunch {
    static let argument = "-ReviewScreen"

    /// The key after `-ReviewScreen`, or nil on a normal launch.
    static var screen: String? {
        #if DEBUG && targetEnvironment(simulator)
        if storeCaptureIndex != nil { return "yard" }
        #endif
        return screen(from: ProcessInfo.processInfo.arguments)
    }

    /// Parses launch arguments. The app reads `screen` once after onboarding.
    static func screen(from arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: argument), index + 1 < arguments.count else {
            return nil
        }
        return arguments[index + 1]
    }

    /// Cover launches pass `-ReviewScreen`. Freeze UIKit transitions so the
    /// screenshot is the destination, not a mid-animation. No-op on watchOS.
    @MainActor static func disableAnimationsIfNeeded() {
        #if os(iOS)
        if ProcessInfo.processInfo.arguments.contains(argument) {
            UIView.setAnimationsEnabled(false)
        }
        #endif
    }
}

#if DEBUG && targetEnvironment(simulator)
var storeCaptureIndex: Int? {
    let process = ProcessInfo.processInfo
    let args = process.arguments
    let routes = [
        "alpine-outpost", "daily-crossing", "lantern-gate", "trail-atlas",
        "far-shore", "crossing-records", "field-awards"
    ]
    if let key = ReviewLaunch.screen(from: args), let index = routes.firstIndex(of: key) {
        return index
    }
    guard args.contains("-AppStoreScreenshots") || process.environment["APPSTORE_SCREENSHOTS"] == "1" else { return nil }
    let index = args.firstIndex(of: "-AppStoreScreenshotScreen")
    let value = index.flatMap { $0 + 1 < args.count ? args[$0 + 1] : nil } ?? process.environment["APPSTORE_SCREENSHOT_SCREEN"]
    return value.flatMap(Int.init).flatMap { routes.indices.contains($0) ? $0 : nil }
}
#endif
