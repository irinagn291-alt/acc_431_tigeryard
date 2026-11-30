import Foundation

/// Why an arc ended. Drift and packed snow both end the run.
enum SinkCause: String, Codable, Sendable, Equatable {
    case drift
    case packedSnow
}

/// Landing that folds Arc into Sink. Yard depth does not change.
struct SinkMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var runID: UUID
    var tileID: UUID
    var column: Int
    var cause: SinkCause
    var dayStamp: Int
}
