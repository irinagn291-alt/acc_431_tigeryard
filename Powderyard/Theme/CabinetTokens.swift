import SwiftUI
import UIKit

/// Spacing, radii, and motion for the cabinet. One unit, two radii, one curve.
enum Cabinet {
    static let unit: CGFloat = 8
    static let hairline: CGFloat = 1
    static let stroke: CGFloat = 2
    static let chip: CGFloat = 14
    static let card: CGFloat = 28
    static let hit: CGFloat = 48
    static let motion = Animation.timingCurve(0.5, 0, 0, 0.75, duration: 0.28)

    static var pad: CGFloat { unit * 2 }
    static var outer: CGFloat { unit * 3 }
    static var block: CGFloat { unit * 4 }
}

/// UIKit colours reached only through `DesignTokens`.
enum CabinetColor {
    static var bg: UIColor { UIColor(DesignTokens.bg) }
    static var surface: UIColor { UIColor(DesignTokens.surface) }
    static var ink: UIColor { UIColor(DesignTokens.ink) }
    static var accent: UIColor { UIColor(DesignTokens.accent) }
    static var muted: UIColor { UIColor(DesignTokens.muted) }
}
