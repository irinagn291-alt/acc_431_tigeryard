import Foundation

/// Disk projection of the in-memory ledger. Writes are atomic and stay off the main actor.
actor LedgerDisk {
    func write(_ data: Data, to url: URL) throws {
        let fileManager = FileManager.default
        let folder = url.deletingLastPathComponent()
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        let backup = url.appendingPathExtension("backup")
        if fileManager.fileExists(atPath: url.path) {
            if fileManager.fileExists(atPath: backup.path) {
                try fileManager.removeItem(at: backup)
            }
            try fileManager.copyItem(at: url, to: backup)
        }
        try data.write(to: url, options: .atomic)
        if fileManager.fileExists(atPath: backup.path) == false {
            try fileManager.copyItem(at: url, to: backup)
        }
    }

    func read(url: URL) -> (data: Data?, note: String?) {
        let backup = url.appendingPathExtension("backup")
        if let data = try? Data(contentsOf: url) {
            if (try? RunLedger.decode(data)) != nil {
                return (data, nil)
            }
            if let previous = try? Data(contentsOf: backup), (try? RunLedger.decode(previous)) != nil {
                return (previous, "Recovered the last saved yard.")
            }
            return (nil, "The yard file was unreadable. Started a fresh ledger.")
        }
        if let previous = try? Data(contentsOf: backup), (try? RunLedger.decode(previous)) != nil {
            return (previous, "Recovered the last saved yard.")
        }
        return (nil, nil)
    }

    func remove(url: URL) throws {
        let fileManager = FileManager.default
        let backup = url.appendingPathExtension("backup")
        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
        if fileManager.fileExists(atPath: backup.path) {
            try fileManager.removeItem(at: backup)
        }
    }
}

/// Seam between the fold and storage. The yard reads `ledger`. Files and UserDefaults are projections.
@MainActor
final class RunLedgerStore {
    static let ledgerKey = "pyd.ledger.v1"
    static let demoKey = "pyd.demo.v1"

    enum SeedPolicy: Sendable {
        case simulatorOnce
        case never
    }

    private(set) var ledger: RunLedger = .empty
    private(set) var recoveryMessage: String?
    private(set) var isReady = false

    private let fileURL: URL
    private let defaults: UserDefaults
    private let seedPolicy: SeedPolicy
    private let disk = LedgerDisk()
    private var saveTask: Task<Void, Never>?

    init(directory: URL, defaults: UserDefaults, seedPolicy: SeedPolicy = .simulatorOnce) {
        self.fileURL = directory.appendingPathComponent("ledger.json")
        self.defaults = defaults
        self.seedPolicy = seedPolicy
    }

    func load() async {
        let loaded = await disk.read(url: fileURL)
        if let data = loaded.data, let decoded = try? RunLedger.decode(data) {
            ledger = decoded
            recoveryMessage = loaded.note
        } else if let blob = defaults.data(forKey: Self.ledgerKey), let decoded = try? RunLedger.decode(blob) {
            ledger = decoded
            recoveryMessage = loaded.note
        } else {
            ledger = seededOrEmpty()
            recoveryMessage = loaded.note
            if ledger.onboardingComplete {
                await writeSnapshot()
            }
        }
        ledger.live?.prepareCourse()
        if let live = ledger.live, live.reachedShore,
           let index = ledger.finished.firstIndex(where: { $0.id == live.id && $0.coursePar == nil }) {
            ledger.finished[index].coursePar = live.par
            await writeSnapshot()
        }
        isReady = true
    }

    func apply(_ event: YardEvent) {
        let step = RunReducer.reduce(event, ledger)
        ledger = step.ledger
        scheduleSave()
    }

    /// First-launch intro is part of the same root. The fold itself does not own it.
    func markOnboardingComplete() {
        guard ledger.onboardingComplete == false else { return }
        ledger.onboardingComplete = true
        scheduleSave()
    }

    func sceneBecameInactive() async {
        await flush()
    }

    func resetAllData() async {
        saveTask?.cancel()
        saveTask = nil
        let keepIntro = ledger.onboardingComplete
        ledger = .empty
        if keepIntro {
            ledger.onboardingComplete = true
        }
        recoveryMessage = nil
        defaults.removeObject(forKey: Self.ledgerKey)
        do {
            try await disk.remove(url: fileURL)
        } catch {
            recoveryMessage = "The old yard file could not be removed."
        }
        await writeSnapshot()
    }

    func flush() async {
        saveTask?.cancel()
        saveTask = nil
        await writeSnapshot()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: 300_000_000)
            } catch {
                return
            }
            guard !Task.isCancelled, let self else { return }
            self.saveTask = nil
            await self.writeSnapshot()
        }
    }

    private func writeSnapshot() async {
        let snapshot = ledger
        do {
            let data = try JSONEncoder().encode(snapshot)
            try await disk.write(data, to: fileURL)
            defaults.set(data, forKey: Self.ledgerKey)
        } catch {
            recoveryMessage = "The yard could not be saved. This run is still here."
        }
    }

    private func seededOrEmpty() -> RunLedger {
        #if targetEnvironment(simulator)
        if seedPolicy == .simulatorOnce, defaults.bool(forKey: Self.demoKey) == false {
            defaults.set(true, forKey: Self.demoKey)
            return SimulatorSeed.make(now: Date())
        }
        #endif
        return .empty
    }
}
