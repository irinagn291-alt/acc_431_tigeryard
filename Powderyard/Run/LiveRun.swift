import Foundation

/// The run currently on the yard. Marks accumulate here until a sink archives it.
struct LiveRun: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var phase: PowderPhase
    var yardDepth: Int
    var chickenColumn: Int
    var dayStamp: Int
    var grid: TileGrid
    var targetTileID: UUID?
    var hopMarks: [HopMark]
    var landMarks: [LandMark]
    var sinkMarks: [SinkMark]
    var earlyMarks: [EarlyMark]
    var doubleMarks: [DoubleMark]
    var footMarks: [FootMark]
    var archived: Bool

    // Optional so runs saved before the lake courses still decode.
    var shoreColumn: Int?

    var lane: Int {
        if let id = landMarks.last?.tileID, let tile = grid.tile(id) { return tile.lane }
        return grid.tiles.first { $0.column == chickenColumn && !$0.isDrift }?.lane ?? 1
    }

    var reachedShore: Bool { shoreColumn == chickenColumn && phase == .perch }

    func canReach(_ tile: SnowTile) -> Bool {
        let distance = tile.column - chickenColumn
        return phase == .perch && !reachedShore && (distance == 1 || (distance == 2 && tile.lane == lane))
    }

    mutating func prepareCourse() {
        guard shoreColumn == nil else { return }
        let finish = max(12, chickenColumn + 4)
        shoreColumn = finish
        DriftSpawner.fillCourse(day: dayStamp, through: finish, grid: &grid)
    }

    /// Minimum hops to the shore on this course, using the same two moves as play.
    var par: Int {
        guard let finish = shoreColumn else { return 0 }
        var cost: [Int: Int] = [:]
        for tile in grid.tiles.sorted(by: { $0.column < $1.column }) where !tile.isDrift {
            let key = tile.column * 3 + tile.lane
            if tile.column == 0 { cost[key] = 0; continue }
            let previous = (0..<3).compactMap { cost[(tile.column - 1) * 3 + $0] }.min()
            let straight = cost[(tile.column - 2) * 3 + tile.lane]
            if let best = [previous, straight].compactMap({ $0 }).min() { cost[key] = best + 1 }
        }
        return (0..<3).compactMap { cost[finish * 3 + $0] }.min() ?? finish
    }

    static func opening(dayStamp: Int) -> LiveRun {
        let grid = DriftSpawner.openingGrid()
        var live = LiveRun(
            id: UUID(),
            phase: .perch,
            yardDepth: 0,
            chickenColumn: 0,
            dayStamp: dayStamp,
            grid: grid,
            targetTileID: nil,
            hopMarks: [],
            landMarks: [],
            sinkMarks: [],
            earlyMarks: [],
            doubleMarks: [],
            footMarks: [],
            archived: false
        )
        live.prepareCourse()
        return live
    }
}

/// A run that has already folded into Sink. Kept so depth history stays monotonic.
struct FinishedRun: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var dayStamp: Int
    var yardDepth: Int
    var hopMarks: [HopMark]
    var landMarks: [LandMark]
    var sinkMarks: [SinkMark]
    var coursePar: Int?
}
