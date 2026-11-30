import Foundation

/// Aggregate phase of one yard run. The reducer folds every mark into exactly
/// one of these cases: waiting on virgin snow, airborne toward a gap, or sunk.
enum PowderPhase: String, Codable, Sendable, Equatable {
    case perch
    case arc
    case sink
}
