import Foundation

/// Mid-air tap. Recorded and refused: phase and yard depth stay as they were.
struct DoubleMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var runID: UUID
    var column: Int
    var dayStamp: Int
}
