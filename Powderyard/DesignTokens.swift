import SwiftUI

/// SPEC section 7. The only place these hex values live — reach colours
/// and the font family through here. Keep this file and its values.
enum DesignTokens {
    /// #092429
    static let bg = Color(red: 0.035, green: 0.14, blue: 0.16)
    static let bgHex = "#092429"
    /// #133b40
    static let surface = Color(red: 0.075, green: 0.23, blue: 0.25)
    static let surfaceHex = "#133b40"
    /// #FFFFFF
    static let ink = Color(red: 1.000000, green: 1.000000, blue: 1.000000)
    static let inkHex = "#FFFFFF"
    /// #ffad5c
    static let accent = Color(red: 1, green: 0.68, blue: 0.36)
    static let accentHex = "#ffad5c"
    /// #b0ccc4
    static let muted = Color(red: 0.69, green: 0.8, blue: 0.77)
    static let mutedHex = "#b0ccc4"
    static let fontFamily = "Georgia"
}
