import Foundation

/// Launch keys for the live screenshot driver. They are not tabs.
enum CoverRoute: Hashable {
    case today
    case log
    case goals
    case atlas, trail
    case yard
    case records
    case settings
    case flurry

    static func resolve(_ key: String?) -> CoverRoute {
        switch key {
        case "log":
            return .log
        case "goals":
            return .goals
        case "records":
            return .records
        case "settings":
            return .settings
        case "flurry", "flurryemptyview":
            return .flurry
        case "atlas": return .atlas
        case "trail": return .trail
        case "today", "yard":
            return .yard
        default:
            return .today
        }
    }
}
