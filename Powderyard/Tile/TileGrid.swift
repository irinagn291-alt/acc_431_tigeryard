import Foundation

/// The columns currently on the yard. Identity is the tile id, never a row index.
struct TileGrid: Codable, Sendable, Equatable {
    var tiles: [SnowTile]

    func tile(_ id: UUID) -> SnowTile? {
        tiles.first { $0.id == id }
    }

    mutating func update(_ tile: SnowTile) {
        guard let index = tiles.firstIndex(where: { $0.id == tile.id }) else { return }
        tiles[index] = tile
    }
}
