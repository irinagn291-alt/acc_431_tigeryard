import Foundation

/// Virgin landing. Folds Arc back to Perch and records the depth after the increment.
struct LandMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var runID: UUID
    var tileID: UUID
    var column: Int
    var depthAfter: Int
    var dayStamp: Int
}
