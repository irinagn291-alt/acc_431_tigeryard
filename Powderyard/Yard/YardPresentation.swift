import Foundation

/// Projection the yard chrome reads. It copies the fold. It does not decide marks.
struct YardPresentation: Sendable, Equatable {
    var phase: PowderPhase?
    var yardDepth: Int
    var bestDepth: Int
    var hopLive: Bool
    var showsFlurry: Bool
    var recovery: String?

    static func project(_ ledger: RunLedger, recovery: String?) -> YardPresentation {
        let live = ledger.live
        let gap = live.flatMap { GapWindow.leadingVirgin(in: $0.grid, chickenColumn: $0.chickenColumn) }
        let hopLive = live?.phase == .perch
            && gap.map { GapWindow.inRange(from: live?.chickenColumn ?? 0, to: $0.column) && $0.acceptsHop } == true
        return YardPresentation(
            phase: live?.phase,
            yardDepth: live?.yardDepth ?? 0,
            bestDepth: ledger.bestDepth,
            hopLive: hopLive,
            showsFlurry: live == nil,
            recovery: recovery
        )
    }
}
