import SwiftUI
import UIKit

/// Six type steps. Every headline, numeral, and drawer title uses this family.
enum GeorgiaType {
    static func display() -> Font {
        Font.custom(DesignTokens.fontFamily, size: 40, relativeTo: .largeTitle)
    }

    static func title() -> Font {
        Font.custom(DesignTokens.fontFamily, size: 28, relativeTo: .title)
    }

    static func headline() -> Font {
        Font.custom(DesignTokens.fontFamily, size: 22, relativeTo: .title2)
    }

    static func body() -> Font {
        Font.custom(DesignTokens.fontFamily, size: 17, relativeTo: .body)
    }

    static func callout() -> Font {
        Font.custom(DesignTokens.fontFamily, size: 15, relativeTo: .callout)
    }

    static func caption() -> Font {
        Font.custom(DesignTokens.fontFamily, size: 13, relativeTo: .caption)
    }

    static func ui(_ size: CGFloat, style: UIFont.TextStyle) -> UIFont {
        let base = UIFont(name: DesignTokens.fontFamily, size: size) ?? .preferredFont(forTextStyle: style)
        return UIFontMetrics(forTextStyle: style).scaledFont(for: base)
    }

    @MainActor static func installBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = CabinetColor.bg
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [
            .foregroundColor: CabinetColor.ink,
            .font: ui(22, style: .title2)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: CabinetColor.ink,
            .font: ui(40, style: .largeTitle)
        ]
        let bar = UINavigationBar.appearance()
        bar.standardAppearance = appearance
        bar.scrollEdgeAppearance = appearance
        bar.compactAppearance = appearance
        bar.tintColor = CabinetColor.ink
    }
}

struct InkText: View {
    var text: String
    var font: Font
    var color: Color = DesignTokens.ink
    var lines: Int? = nil

    var body: some View {
        Text(verbatim: NSLocalizedString(text, comment: ""))
            .font(font)
            .foregroundStyle(color)
            .lineLimit(lines)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum CabinetFormat {
    static func integer(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "—"
    }

    static func percent(lands: Int, hops: Int) -> String {
        guard hops > 0 else { return "—" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.maximumFractionDigits = 0
        let ratio = Double(lands) / Double(hops)
        return formatter.string(from: NSNumber(value: ratio)) ?? "—"
    }

    static func day(_ stamp: Int) -> String {
        var parts = DateComponents()
        parts.year = stamp / 10_000
        parts.month = (stamp / 100) % 100
        parts.day = stamp % 100
        let calendar = Calendar.current
        guard let date = calendar.date(from: parts) else { return "—" }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: calendar.startOfDay(for: date))
    }

    static func countLabel(_ value: Int, singular: String, plural: String) -> String {
        let number = integer(value)
        return value == 1 ? "\(number) \(singular)" : "\(number) \(plural)"
    }
}
