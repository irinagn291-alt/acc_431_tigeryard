import SwiftUI

/// Filled primary, quiet material, and a destructive variant that does not wear accent.
struct CabinetButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case quiet
        case destructive
    }

    var kind: Kind = .primary
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduce

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed && enabled
        configuration.label
            .font(GeorgiaType.callout())
            .foregroundStyle(kind == .primary ? DesignTokens.bg : DesignTokens.ink)
            .frame(maxWidth: .infinity, minHeight: Cabinet.hit)
            .padding(.horizontal, Cabinet.pad)
            .background {
                switch kind {
                case .primary:
                    RoundedRectangle(cornerRadius: Cabinet.chip, style: .continuous)
                        .fill(DesignTokens.accent.opacity(pressed ? 0.82 : 1))
                case .quiet:
                    RoundedRectangle(cornerRadius: Cabinet.chip, style: .continuous)
                        .fill(.regularMaterial)
                case .destructive:
                    RoundedRectangle(cornerRadius: Cabinet.chip, style: .continuous)
                        .fill(DesignTokens.surface.opacity(pressed ? 0.7 : 1))
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: Cabinet.chip, style: .continuous)
                    .stroke(DesignTokens.muted.opacity(kind == .primary ? 0.25 : 0.55), lineWidth: Cabinet.hairline)
            }
            .contentShape(RoundedRectangle(cornerRadius: Cabinet.chip, style: .continuous))
            .opacity(enabled ? (pressed ? 0.72 : 1) : 0.4)
            .scaleEffect(reduce || !pressed ? 1 : 0.98)
            .animation(reduce ? .easeOut(duration: 0.2) : Cabinet.motion, value: pressed)
    }

}

struct CabinetPlate: ViewModifier {
    var radius: CGFloat = Cabinet.card

    func body(content: Content) -> some View {
        content
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(DesignTokens.muted.opacity(0.45), lineWidth: Cabinet.hairline)
            }
    }
}

struct StaggerIn: ViewModifier {
    var index: Int
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var shown = !UIView.areAnimationsEnabled

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduce ? 0 : Cabinet.unit)
            .onAppear {
                guard !shown else { return }
                let delay = reduce ? 0 : min(0.36, Double(index) * 0.05)
                let animation: Animation = reduce ? .easeOut(duration: 0.2) : Cabinet.motion.delay(delay)
                withAnimation(animation) {
                    shown = true
                }
            }
    }
}

struct RecoveryBanner: View {
    var message: String
    var retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Cabinet.unit) {
            InkText(text: message, font: GeorgiaType.body(), color: DesignTokens.ink)
            Button("Try again", action: retry)
                .buttonStyle(CabinetButtonStyle(kind: .quiet))
        }
        .padding(Cabinet.pad)
        .modifier(CabinetPlate())
    }
}
