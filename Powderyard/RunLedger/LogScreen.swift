import SwiftUI

/// Saved runs, one row each. A readout, not a stack of equal cards.
struct LogScreen: View {
    @ObservedObject var session: YardSession

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Cabinet.pad) {
                if let recovery = session.recovery {
                    RecoveryBanner(message: recovery) {
                        Task { await session.retryLoad() }
                    }
                }
                if session.ledger.finished.isEmpty {
                    ContentUnavailableView("No finished crossings yet", systemImage: "map")
                        .frame(minHeight: 480)
                } else {
                    InkText(
                        text: CabinetFormat.integer(session.ledger.finished.count),
                        font: GeorgiaType.display(),
                        color: DesignTokens.accent
                    )
                    InkText(text: "Saved runs", font: GeorgiaType.body(), color: DesignTokens.muted)
                    ForEach(Array(session.ledger.finished.reversed().enumerated()), id: \.element.id) { index, run in
                        runRow(run)
                            .modifier(StaggerIn(index: index))
                    }
                }
            }
            .padding(Cabinet.outer)
            .padding(.bottom, Cabinet.block)
        }
        .background(DesignTokens.bg.ignoresSafeArea())
    }

    private func runRow(_ run: FinishedRun) -> some View {
        VStack(alignment: .leading, spacing: Cabinet.unit) {
            HStack(alignment: .firstTextBaseline, spacing: Cabinet.unit) {
                Text(CabinetFormat.day(run.dayStamp))
                    .font(GeorgiaType.body())
                    .foregroundStyle(DesignTokens.ink)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: Cabinet.unit)
                Text(CabinetFormat.integer(run.yardDepth))
                    .font(GeorgiaType.title())
                    .foregroundStyle(DesignTokens.ink)
                    .layoutPriority(1)
                    .fixedSize(horizontal: true, vertical: true)
            }
            InkText(
                text: endLabel(run),
                font: GeorgiaType.caption(),
                color: DesignTokens.muted,
                lines: 2
            )
            InkText(
                text: String(localized: "Clean landings \(CabinetFormat.percent(lands: run.landMarks.count, hops: run.hopMarks.count))"),
                font: GeorgiaType.caption(),
                color: DesignTokens.muted
            )
        }
        .padding(Cabinet.pad)
        .modifier(CabinetPlate(radius: Cabinet.chip))
    }

    private func endLabel(_ run: FinishedRun) -> String {
        switch run.sinkMarks.last?.cause {
        case .drift:
            return "The ice cracked"
        case .packedSnow:
            return "Ended on packed snow"
        case nil:
            return "Across the lake"
        }
    }
}
