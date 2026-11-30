import Foundation

/// One cell of the yard. A hop is legal only when `isDrift` is false and
/// `footprintAge` is still zero. Any older age is packed snow.
struct SnowTile: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var column: Int
    var lane: Int
    var isDrift: Bool
    var footprintAge: Int

    var acceptsHop: Bool {
        !isDrift && footprintAge == 0
    }
}
