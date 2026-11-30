import Foundation

/// What a tap or a landing asks the fold to do. The reducer reads the tiles itself.
enum YardEvent: Sendable, Equatable {
    case tap
    case jump(UUID)
    case land(tileID: UUID)
    case beginRun(dayStamp: Int)
}

/// Result of one fold step. `refused` means phase and depth were left unchanged.
struct FoldStep: Sendable, Equatable {
    var ledger: RunLedger
    var refused: Bool
    var wroteFlurry: Bool
}

/// Folds the yard. Perch, Arc, and Sink are the only phases a live run can hold.
enum RunReducer {
    static func reduce(_ event: YardEvent, _ ledger: RunLedger) -> FoldStep {
        switch event {
        case .jump(let id):
            guard let live = ledger.live, let tile = live.grid.tile(id), live.canReach(tile) else {
                return FoldStep(ledger: ledger, refused: true, wroteFlurry: false)
            }
            return launch(live, toward: tile, in: ledger)
        case .tap:
            return tap(ledger)
        case .land(let tileID):
            return land(tileID, ledger)
        case .beginRun(let dayStamp):
            return begin(dayStamp, ledger)
        }
    }

    private static func tap(_ ledger: RunLedger) -> FoldStep {
        guard var live = ledger.live else {
            var next = ledger
            next.flurries.append(Flurry(id: UUID(), dayStamp: DayStamp.yyyymmdd(Date())))
            return FoldStep(ledger: next, refused: false, wroteFlurry: true)
        }
        if live.phase == .arc {
            live.doubleMarks.append(
                DoubleMark(id: UUID(), runID: live.id, column: live.chickenColumn, dayStamp: live.dayStamp)
            )
            var next = ledger
            next.live = live
            return FoldStep(ledger: next, refused: true, wroteFlurry: false)
        }
        guard live.phase == .perch, !live.reachedShore else {
            return FoldStep(ledger: ledger, refused: true, wroteFlurry: false)
        }
        guard let gap = GapWindow.leadingVirgin(in: live.grid, chickenColumn: live.chickenColumn) else {
            live.earlyMarks.append(
                EarlyMark(id: UUID(), runID: live.id, chickenColumn: live.chickenColumn, gapColumn: nil, dayStamp: live.dayStamp)
            )
            var next = ledger
            next.live = live
            return FoldStep(ledger: next, refused: false, wroteFlurry: false)
        }
        guard GapWindow.inRange(from: live.chickenColumn, to: gap.column), gap.acceptsHop else {
            live.earlyMarks.append(
                EarlyMark(id: UUID(), runID: live.id, chickenColumn: live.chickenColumn, gapColumn: gap.column, dayStamp: live.dayStamp)
            )
            var next = ledger
            next.live = live
            return FoldStep(ledger: next, refused: false, wroteFlurry: false)
        }
        return launch(live, toward: gap, in: ledger)
    }

    private static func launch(_ source: LiveRun, toward gap: SnowTile, in ledger: RunLedger) -> FoldStep {
        var live = source
        live.hopMarks.append(
            HopMark(
                id: UUID(),
                runID: live.id,
                fromColumn: live.chickenColumn,
                toColumn: gap.column,
                dayStamp: live.dayStamp
            )
        )
        live.targetTileID = gap.id
        live.phase = .arc
        var next = ledger
        next.live = live
        return FoldStep(ledger: next, refused: false, wroteFlurry: false)
    }

    private static func land(_ tileID: UUID, _ ledger: RunLedger) -> FoldStep {
        guard var live = ledger.live, live.phase == .arc else {
            return FoldStep(ledger: ledger, refused: true, wroteFlurry: false)
        }
        guard let tile = live.grid.tile(tileID) else {
            return FoldStep(ledger: ledger, refused: true, wroteFlurry: false)
        }
        let missedTarget = live.targetTileID != tileID
        if missedTarget || tile.isDrift || tile.footprintAge > 0 {
            let cause: SinkCause = tile.isDrift ? .drift : .packedSnow
            live.sinkMarks.append(
                SinkMark(
                    id: UUID(),
                    runID: live.id,
                    tileID: tile.id,
                    column: tile.column,
                    cause: cause,
                    dayStamp: live.dayStamp
                )
            )
            live.phase = .sink
            live.targetTileID = nil
            var next = ledger
            if !live.archived {
                next.finished.append(archive(live))
                live.archived = true
            }
            next.live = live
            return FoldStep(ledger: next, refused: false, wroteFlurry: false)
        }
        let departed = live.grid.tiles.first { $0.column == live.chickenColumn && $0.lane == live.lane }
        live.yardDepth += tile.column - live.chickenColumn
        live.landMarks.append(
            LandMark(
                id: UUID(),
                runID: live.id,
                tileID: tile.id,
                column: tile.column,
                depthAfter: live.yardDepth,
                dayStamp: live.dayStamp
            )
        )
        if let departed {
            FootprintDecay.stampDeparture(
                tileID: departed.id,
                grid: &live.grid,
                marks: &live.footMarks,
                dayStamp: live.dayStamp
            )
        }
        live.chickenColumn = tile.column
        live.phase = .perch
        live.targetTileID = nil
        var next = ledger
        if live.reachedShore && !live.archived {
            next.finished.append(archive(live))
            live.archived = true
        }
        next.live = live
        return FoldStep(ledger: next, refused: false, wroteFlurry: false)
    }

    private static func begin(_ dayStamp: Int, _ ledger: RunLedger) -> FoldStep {
        if let live = ledger.live, live.phase != .sink && !live.reachedShore {
            return FoldStep(ledger: ledger, refused: true, wroteFlurry: false)
        }
        var next = ledger
        next.live = LiveRun.opening(dayStamp: dayStamp)
        return FoldStep(ledger: next, refused: false, wroteFlurry: false)
    }

    private static func archive(_ live: LiveRun) -> FinishedRun {
        FinishedRun(
            id: live.id,
            dayStamp: live.dayStamp,
            yardDepth: live.yardDepth,
            hopMarks: live.hopMarks,
            landMarks: live.landMarks,
            sinkMarks: live.sinkMarks,
            coursePar: live.reachedShore ? live.par : nil
        )
    }
}
