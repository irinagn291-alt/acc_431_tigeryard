import Foundation

/// Tap while Perch before the leading gap has entered hop range. Phase stays Perch.
struct EarlyMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var runID: UUID
    var chickenColumn: Int
    var gapColumn: Int?
    var dayStamp: Int
}
