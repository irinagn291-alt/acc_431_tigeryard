import Foundation
import UIKit

/// Display model for the lane. The fold stays in the ledger. This only copies it.
struct YardChrome: Equatable {
    var depthText: String
    var bestText: String
    var phaseText: String
    var dayText: String
    var status: String
    var hopTitle: String
    var hopEnabled: Bool
    var tiles: [SnowTile]
    var chickenColumn: Int
    var phase: PowderPhase?
    var targetID: UUID?
    var highlightID: UUID?
    var hopToken: Int
    var flakes: Int
    var primaryIsStart: Bool
}

/// The yard reads the ledger through this seam and sends taps back as events.
@MainActor
final class YardSession: ObservableObject {
    let store: RunLedgerStore

    @Published private(set) var ledger: RunLedger = .empty
    @Published private(set) var recovery: String?
    @Published private(set) var isReady = false
    @Published private(set) var status = ""
    @Published private(set) var hopToken = 0
    @Published private(set) var route: CoverRoute = .today
    @Published var creak = true
    @Published var haptics = true
    @Published var flakes = 1

    private var wasArc = false
    private var booted = false
    private var didConsumeLaunch = false
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        store = RunLedgerStore(
            directory: Self.directory(),
            defaults: defaults,
            seedPolicy: ReviewLaunch.screen == nil ? .never : .simulatorOnce
        )
        if defaults.object(forKey: Self.creakKey) != nil {
            creak = defaults.bool(forKey: Self.creakKey)
        }
        if defaults.object(forKey: Self.hapticsKey) != nil {
            haptics = defaults.bool(forKey: Self.hapticsKey)
        }
        if defaults.object(forKey: Self.flakesKey) != nil {
            flakes = min(2, max(0, defaults.integer(forKey: Self.flakesKey)))
        }
    }

    var presentation: YardPresentation {
        YardPresentation.project(ledger, recovery: recovery)
    }

    var chrome: YardChrome {
        let live = ledger.live
        let phase = live?.phase
        let starting = live == nil || phase == .sink
        let airborne = phase == .arc
        let title: String
        if live == nil {
            title = "Start a run"
        } else if phase == .sink {
            title = "Start again"
        } else if airborne {
            title = "In the air"
        } else if presentation.hopLive {
            title = "Hop"
        } else {
            title = "Wait"
        }
        let phaseText: String
        switch phase {
        case .perch:
            phaseText = "Perched"
        case .arc:
            phaseText = "In the air"
        case .sink:
            phaseText = "Stopped"
        case nil:
            phaseText = "Clear"
        }
        return YardChrome(
            depthText: CabinetFormat.integer(live?.yardDepth ?? 0),
            bestText: CabinetFormat.integer(ledger.bestDepth),
            phaseText: phaseText,
            dayText: CabinetFormat.day(live?.dayStamp ?? DayStamp.yyyymmdd(Date())),
            status: status,
            hopTitle: title,
            hopEnabled: starting || (presentation.hopLive && !airborne),
            tiles: live?.grid.tiles ?? [],
            chickenColumn: live?.chickenColumn ?? 0,
            phase: phase,
            targetID: live?.targetTileID,
            highlightID: highlightID,
            hopToken: hopToken,
            flakes: flakes,
            primaryIsStart: starting
        )
    }

    func bootstrap() async {
        guard !booted else { return }
        booted = true
        #if DEBUG && targetEnvironment(simulator)
        if let index = storeCaptureIndex {
            ledger = Self.storePreview(finish: index == 4)
            isReady = true
            return
        }
        #endif
        await store.load()
        pull()
        if status.isEmpty {
            status = presentation.hopLive
                ? "Bright snow is ready. Tap Hop."
                : "The snow is clear. Start a run."
        }
        consumeLaunchIfReady()
    }

    func retryLoad() async {
        await store.load()
        pull()
    }

    func refreshDay() {
        #if DEBUG && targetEnvironment(simulator)
        if storeCaptureIndex != nil { return }
        #endif
        pull()
    }

    func finishIntro() {
        store.markOnboardingComplete()
        if store.ledger.live == nil {
            store.apply(.beginRun(dayStamp: DayStamp.yyyymmdd(Date())))
        }
        pull()
        if presentation.hopLive {
            status = "Bright snow is ready. Tap Hop."
        }
        consumeLaunchIfReady()
    }

    func hop() {
        let beforeEarly = ledger.live?.earlyMarks.count ?? 0
        let beforeDouble = ledger.live?.doubleMarks.count ?? 0
        let beforePhase = ledger.live?.phase
        store.apply(.tap)
        pull()
        if ledger.live?.phase == .arc && beforePhase != .arc {
            status = "In the air. The bright snow is the landing."
        } else if (ledger.live?.doubleMarks.count ?? 0) > beforeDouble {
            status = "Still in the air. That extra tap does nothing."
        } else if (ledger.live?.earlyMarks.count ?? 0) > beforeEarly {
            status = "Too soon. Wait until the bright snow is close."
        } else if ledger.live == nil {
            status = "Nothing is on the snow yet. Start a run."
        }
    }

    func jump(to tile: SnowTile) {
        guard ledger.live?.canReach(tile) == true else { return }
        store.apply(.jump(tile.id))
        pull()
    }

    func land(on tileID: UUID) {
        guard ledger.live?.phase == .arc else { return }
        let beforeDepth = ledger.live?.yardDepth ?? 0
        store.apply(.land(tileID: tileID))
        pull()
        if ledger.live?.phase == .sink {
            status = "That snow did not hold. Depth stays where it was."
        } else if (ledger.live?.yardDepth ?? 0) > beforeDepth {
            if creak {
                CreakSynth.play()
            }
            if haptics {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
            status = "Clean landing. Tap Hop when the next bright snow is close."
        } else {
            status = "That landing did not count."
        }
    }

    func startRun() {
        store.apply(.beginRun(dayStamp: DayStamp.yyyymmdd(Date())))
        pull()
        status = presentation.hopLive
            ? "Bright snow is ready. Tap Hop."
            : "The run is ready."
    }

    func primaryTap() {
        if chrome.primaryIsStart {
            startRun()
        } else {
            hop()
        }
    }

    func setCreak(_ value: Bool) {
        creak = value
        defaults.set(value, forKey: Self.creakKey)
    }

    func setHaptics(_ value: Bool) {
        haptics = value
        defaults.set(value, forKey: Self.hapticsKey)
    }

    func setFlakes(_ value: Int) {
        flakes = min(2, max(0, value))
        defaults.set(flakes, forKey: Self.flakesKey)
    }

    func resetAll() async {
        await store.resetAllData()
        pull()
        route = .today
        status = "Saved runs are gone. Start a run when you want fresh snow."
    }

    func wentInactive() async {
        await store.sceneBecameInactive()
    }

    private var highlightID: UUID? {
        guard let live = ledger.live else { return nil }
        if live.phase == .arc {
            return live.targetTileID
        }
        guard live.phase == .perch,
              let gap = GapWindow.leadingVirgin(in: live.grid, chickenColumn: live.chickenColumn),
              GapWindow.inRange(from: live.chickenColumn, to: gap.column),
              gap.acceptsHop
        else { return nil }
        return gap.id
    }

    private func pull() {
        ledger = store.ledger
        recovery = store.recoveryMessage
        isReady = store.isReady
        let arc = ledger.live?.phase == .arc
        if arc && !wasArc {
            hopToken += 1
        }
        wasArc = arc
    }

    private func consumeLaunchIfReady() {
        guard isReady, ledger.onboardingComplete, !didConsumeLaunch else { return }
        didConsumeLaunch = true
        route = CoverRoute.resolve(ReviewLaunch.screen)
    }

    private static let creakKey = "pyd.creak.enabled"
    private static let hapticsKey = "pyd.haptics.enabled"
    private static let flakesKey = "pyd.flakes.level"

    private static func directory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let url = base.appendingPathComponent("com.powderyard.yard", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

#if DEBUG && targetEnvironment(simulator)
extension YardSession {
    fileprivate static func storePreview(finish: Bool) -> RunLedger {
        var ledger = RunLedger.empty
        ledger.onboardingComplete = true
        for (offset, depth) in [3, 5, 12, 7, 12, 9, finish ? 12 : 6].enumerated() {
            let date = Calendar.current.date(byAdding: .day, value: offset - 6, to: Date()) ?? Date()
            ledger = RunReducer.reduce(.beginRun(dayStamp: DayStamp.yyyymmdd(date)), ledger).ledger
            while let run = ledger.live, run.phase == .perch, !run.reachedShore {
                let choices = run.grid.tiles.filter { run.canReach($0) }
                let wantsCrack = offset < 6 && run.chickenColumn >= depth
                if offset == 6 && run.chickenColumn >= depth { break }
                let landing = wantsCrack ? choices.first(where: \.isDrift) : nil
                guard let tile = landing ?? choices.filter({ !$0.isDrift }).max(by: { $0.column < $1.column }) else { break }
                ledger = RunReducer.reduce(.jump(tile.id), ledger).ledger
                ledger = RunReducer.reduce(.land(tileID: tile.id), ledger).ledger
            }
        }
        return ledger
    }
}
#endif
