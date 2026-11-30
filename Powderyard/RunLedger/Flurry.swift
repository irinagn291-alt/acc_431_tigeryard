import Foundation

/// Written when the yard has no live run. The fold stays empty until a run begins.
struct Flurry: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var dayStamp: Int
}
