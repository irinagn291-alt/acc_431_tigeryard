import Foundation

/// Builds drift columns that always keep a virgin gap inside the hop window.
enum DriftSpawner {
    static func column(index: Int, gapLane: Int = 0) -> [SnowTile] {
        (0..<3).map { lane in
            SnowTile(
                id: UUID(),
                column: index,
                lane: lane,
                isDrift: lane != gapLane,
                footprintAge: 0
            )
        }
    }

    /// Opening frame: perch on virgin column zero, column one gap already in range, drift visible.
    static func openingGrid() -> TileGrid {
        TileGrid(tiles: column(index: 0, gapLane: 1))
    }

    static func fillCourse(day: Int, through finish: Int, grid: inout TileGrid) {
        var seed = UInt64(truncatingIfNeeded: day)
        let present = Set(grid.tiles.map(\.column))
        for row in 1...finish {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            guard !present.contains(row) else { continue }
            let bits = seed >> 32
            let lane = Int(bits % 3)
            var tiles = column(index: row, gapLane: lane)
            if row.isMultiple(of: 3) || row == 1 {
                tiles[(lane + 1 + Int((bits >> 8) % 2)) % 3].isDrift = false
            }
            grid.tiles.append(contentsOf: tiles)
        }
    }

    static func appendAhead(of column: Int, grid: inout TileGrid) {
        let next = column + GapWindow.nearest
        let already = grid.tiles.contains { $0.column == next && $0.acceptsHop }
        if already { return }
        grid.tiles.append(contentsOf: self.column(index: next))
    }
}
