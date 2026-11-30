import Foundation

/// Commit written when a perch tap finds an in-range virgin gap and folds into Arc.
struct HopMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var runID: UUID
    var fromColumn: Int
    var toColumn: Int
    var dayStamp: Int
}
