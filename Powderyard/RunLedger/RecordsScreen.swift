import SwiftUI

/// Best depth, a chart of recent runs, and a way into crossings and milestones.
struct RecordsScreen: View {
    @ObservedObject var session: YardSession
    let startCrossing: () -> Void

    private var runs: [FinishedRun] { session.ledger.finished }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Cabinet.pad) {
                if let recovery = session.recovery {
                    RecoveryBanner(message: recovery) {
                        Task { await session.retryLoad() }
                    }
                }
                if runs.isEmpty && (session.ledger.live?.yardDepth ?? 0) == 0 {
                    FlurryEmptyView(action: startCrossing)
                        .frame(minHeight: 480)
                } else {
                    hero
                    chart
                    accuracy
                    NavigationLink {
                        LogScreen(session: session)
                            .navigationTitle("Crossings")
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        Label("See crossings", systemImage: "list.bullet")
                    }
                    .buttonStyle(CabinetButtonStyle(kind: .quiet))
                    NavigationLink {
                        GoalsScreen(session: session)
                            .navigationTitle("Awards")
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        Label("Awards", systemImage: "rosette")
                    }
                    .buttonStyle(CabinetButtonStyle(kind: .quiet))
                }
            }
            .padding(Cabinet.outer)
            .padding(.bottom, Cabinet.block)
        }
        .background(DesignTokens.bg.ignoresSafeArea())
        .navigationTitle("Depth")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DesignTokens.bg, for: .navigationBar)
    }

    private var hero: some View {
        HStack(alignment: .center, spacing: Cabinet.pad) {
            VStack(alignment: .leading, spacing: Cabinet.unit) {
                InkText(text: "Best depth", font: GeorgiaType.caption(), color: DesignTokens.muted)
                Text(CabinetFormat.integer(session.ledger.bestDepth))
                    .font(GeorgiaType.display())
                    .foregroundStyle(DesignTokens.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                InkText(
                    text: "Columns crossed on the deepest run.",
                    font: GeorgiaType.body(),
                    color: DesignTokens.ink
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image("AlpineLake")
                .resizable()
                .scaledToFill()
                .frame(width: Cabinet.unit * 14, height: Cabinet.unit * 14)
                .clipShape(RoundedRectangle(cornerRadius: Cabinet.chip, style: .continuous))
                .accessibilityHidden(true)
        }
        .padding(Cabinet.outer)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DesignTokens.surface)
        .clipShape(RoundedRectangle(cornerRadius: Cabinet.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Cabinet.card, style: .continuous)
                .stroke(DesignTokens.muted.opacity(0.45), lineWidth: Cabinet.hairline)
        }
    }

    private var chart: some View {
        VStack(alignment: .leading, spacing: Cabinet.unit) {
            InkText(text: "Recent runs", font: GeorgiaType.headline())
            HStack(alignment: .bottom, spacing: Cabinet.unit) {
                let peak = max(runs.suffix(7).map(\.yardDepth).max() ?? 1, 1)
                ForEach(runs.suffix(7)) { run in
                    VStack(spacing: Cabinet.unit) {
                        Text(CabinetFormat.integer(run.yardDepth))
                            .font(GeorgiaType.caption())
                            .foregroundStyle(DesignTokens.ink)
                            .fixedSize()
                        RoundedRectangle(cornerRadius: Cabinet.chip, style: .continuous)
                            .fill(DesignTokens.ink.opacity(0.85))
                            .frame(height: barHeight(run.yardDepth, peak: peak))
                    }
                    .frame(maxWidth: .infinity, alignment: .bottom)
                }
            }
            .frame(minHeight: Cabinet.unit * 20, alignment: .bottom)
        }
        .padding(Cabinet.pad)
        .modifier(CabinetPlate())
    }

    private var accuracy: some View {
        let hops = runs.reduce(0) { $0 + $1.hopMarks.count }
        let lands = runs.reduce(0) { $0 + $1.landMarks.count }
        return VStack(alignment: .leading, spacing: Cabinet.unit) {
            InkText(text: "Clean landings", font: GeorgiaType.headline())
            InkText(
                text: CabinetFormat.percent(lands: lands, hops: hops),
                font: GeorgiaType.title()
            )
            InkText(
                text: "Share of hops that found untouched snow.",
                font: GeorgiaType.body(),
                color: DesignTokens.muted
            )
        }
        .padding(Cabinet.pad)
        .modifier(CabinetPlate())
    }

    private func barHeight(_ depth: Int, peak: Int) -> CGFloat {
        let ratio = CGFloat(depth) / CGFloat(max(peak, 1))
        return max(Cabinet.unit, ratio * Cabinet.unit * 14)
    }

}
