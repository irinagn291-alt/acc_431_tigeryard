import Foundation

/// Single persisted root. The yard is this ledger folded over its live run and finished runs.
struct RunLedger: Codable, Sendable, Equatable {
    var schemaVersion: Int
    var finished: [FinishedRun]
    var live: LiveRun?
    var flurries: [Flurry]
    var onboardingComplete: Bool

    static let currentSchema = 1

    static let empty = RunLedger(
        schemaVersion: currentSchema,
        finished: [],
        live: nil,
        flurries: [],
        onboardingComplete: false
    )

    /// Deepest column reached. Derived from runs so the file cannot disagree with the marks.
    var bestDepth: Int {
        let archived = finished.map(\.yardDepth).max() ?? 0
        return max(archived, live?.yardDepth ?? 0)
    }

    var hopMarks: [HopMark] {
        finished.flatMap(\.hopMarks) + (live?.archived == false ? live?.hopMarks ?? [] : [])
    }

    var landMarks: [LandMark] {
        finished.flatMap(\.landMarks) + (live?.archived == false ? live?.landMarks ?? [] : [])
    }

    var sinkMarks: [SinkMark] {
        finished.flatMap(\.sinkMarks) + (live?.archived == false ? live?.sinkMarks ?? [] : [])
    }

    enum CodingKeys: String, CodingKey {
        case schemaVersion
        case finished
        case live
        case flurries
        case onboardingComplete
    }

    init(
        schemaVersion: Int,
        finished: [FinishedRun],
        live: LiveRun?,
        flurries: [Flurry],
        onboardingComplete: Bool
    ) {
        self.schemaVersion = schemaVersion
        self.finished = finished
        self.live = live
        self.flurries = flurries
        self.onboardingComplete = onboardingComplete
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decode(Int.self, forKey: .schemaVersion)
        switch version {
        case 1:
            schemaVersion = version
            finished = try container.decode([FinishedRun].self, forKey: .finished)
            live = try container.decodeIfPresent(LiveRun.self, forKey: .live)
            flurries = try container.decode([Flurry].self, forKey: .flurries)
            onboardingComplete = try container.decode(Bool.self, forKey: .onboardingComplete)
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .schemaVersion,
                in: container,
                debugDescription: "Unknown yard schema \(version)."
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(schemaVersion, forKey: .schemaVersion)
        try container.encode(finished, forKey: .finished)
        try container.encodeIfPresent(live, forKey: .live)
        try container.encode(flurries, forKey: .flurries)
        try container.encode(onboardingComplete, forKey: .onboardingComplete)
    }

    static func decode(_ data: Data) throws -> RunLedger {
        try JSONDecoder().decode(RunLedger.self, from: data)
    }
}
