import Foundation

/// Hop span in columns. The leading virgin gap is the nearest fresh snow ahead of the chicken.
enum GapWindow {
    static let nearest = 1
    static let farthest = 2

    static func inRange(from column: Int, to target: Int) -> Bool {
        let span = target - column
        return span >= nearest && span <= farthest
    }

    static func leadingVirgin(in grid: TileGrid, chickenColumn: Int) -> SnowTile? {
        grid.tiles
            .filter { $0.column > chickenColumn && $0.acceptsHop }
            .min { lhs, rhs in
                if lhs.column != rhs.column { return lhs.column < rhs.column }
                return lhs.lane < rhs.lane
            }
    }
}
