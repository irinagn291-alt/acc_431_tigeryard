import Foundation

/// Fade stamp left on a tile the chicken has left. `age` climbs toward `fadeTTL`.
struct FootMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var tileID: UUID
    var fadeTTL: Int
    var age: Int
    var dayStamp: Int
}
