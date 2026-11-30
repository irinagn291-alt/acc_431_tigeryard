import SwiftUI

/// Full-page empty state used when no runs are saved.
struct FlurryEmptyView: View {
    var action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Cabinet.pad) {
            InkText(text: "Fresh snow is waiting", font: GeorgiaType.display())
            InkText(
                text: "Guide the snow hen across the lake in as few hops as possible. A new crossing opens every day.",
                font: GeorgiaType.body(),
                color: DesignTokens.muted
            )
            Image("SnowHen")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(Cabinet.pad)
                .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: Cabinet.card, style: .continuous))
                .accessibilityHidden(true)
            Button("Start a run", action: action)
                .buttonStyle(CabinetButtonStyle(kind: .primary))
        }
        .padding(Cabinet.outer)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(DesignTokens.bg.ignoresSafeArea())
    }
}
