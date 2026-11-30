import XCTest
@testable import Powderyard

@MainActor
final class PowderyardTests: XCTestCase {
    private var directory: URL!
    private var defaults: UserDefaults!
    private var suiteName = ""

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("powderyard-tests-\(UUID().uuidString)", isDirectory: true)
        suiteName = "powderyard.tests.\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() async throws {
        if let directory {
            try? FileManager.default.removeItem(at: directory)
        }
        if suiteName.isEmpty == false {
            defaults.removePersistentDomain(forName: suiteName)
        }
        directory = nil
        defaults = nil
    }

    func test_reviewLaunchParsesScreenArgument() {
        XCTAssertEqual(ReviewLaunch.screen(from: ["Powderyard", "-ReviewScreen", "today"]), "today")
        XCTAssertEqual(ReviewLaunch.screen(from: ["Powderyard", "-ReviewScreen", "log"]), "log")
        XCTAssertEqual(ReviewLaunch.screen(from: ["Powderyard", "-ReviewScreen", "goals"]), "goals")
        XCTAssertEqual(ReviewLaunch.screen(from: ["Powderyard", "-ReviewScreen", "records"]), "records")
        XCTAssertNil(ReviewLaunch.screen(from: ["Powderyard"]))
        XCTAssertNil(ReviewLaunch.screen(from: ["Powderyard", "-ReviewScreen"]))
    }

    func test_seedOpensWithHopLiveAndHistoricalRuns() {
        let ledger = SimulatorSeed.make(now: Date())
        XCTAssertEqual(ledger.finished.count, 4)
        XCTAssertEqual(ledger.live?.phase, .perch)
        XCTAssertEqual(ledger.live?.chickenColumn, 0)
        XCTAssertEqual(ledger.bestDepth, 9)
        let face = YardPresentation.project(ledger, recovery: nil)
        XCTAssertTrue(face.hopLive)
        XCTAssertFalse(face.showsFlurry)
        XCTAssertEqual(face.phase, .perch)
    }

    func test_virginGapHopIncreasesDepthAndPacksDepartedSnow() throws {
        var ledger = RunLedger.empty
        ledger = RunReducer.reduce(.beginRun(dayStamp: 20261022), ledger).ledger
        let before = try XCTUnwrap(ledger.live)
        let gap = try XCTUnwrap(GapWindow.leadingVirgin(in: before.grid, chickenColumn: before.chickenColumn))
        XCTAssertTrue(gap.acceptsHop)
        XCTAssertTrue(GapWindow.inRange(from: 0, to: gap.column))

        let hopped = RunReducer.reduce(.tap, ledger)
        XCTAssertFalse(hopped.refused)
        XCTAssertEqual(hopped.ledger.live?.phase, .arc)
        XCTAssertEqual(hopped.ledger.live?.hopMarks.count, 1)
        XCTAssertEqual(hopped.ledger.live?.yardDepth, 0)

        let target = try XCTUnwrap(hopped.ledger.live?.targetTileID)
        let landed = RunReducer.reduce(.land(tileID: target), hopped.ledger)
        let live = try XCTUnwrap(landed.ledger.live)
        XCTAssertEqual(live.phase, .perch)
        XCTAssertEqual(live.yardDepth, 1)
        XCTAssertEqual(live.landMarks.count, 1)
        XCTAssertEqual(live.footMarks.count, 1)
        XCTAssertEqual(live.footMarks[0].fadeTTL, FootprintDecay.fadeTTL)
        let departed = try XCTUnwrap(live.grid.tile(live.footMarks[0].tileID))
        XCTAssertEqual(departed.footprintAge, 1)
        XCTAssertFalse(departed.acceptsHop)
        XCTAssertGreaterThanOrEqual(live.yardDepth, before.yardDepth)
    }

    func test_depthStaysMonotonicAcrossLandsAndSink() throws {
        var ledger = RunReducer.reduce(.beginRun(dayStamp: 20261022), .empty).ledger
        var depths: [Int] = []
        for _ in 0..<3 {
            ledger = RunReducer.reduce(.tap, ledger).ledger
            let target = try XCTUnwrap(ledger.live?.targetTileID)
            ledger = RunReducer.reduce(.land(tileID: target), ledger).ledger
            depths.append(try XCTUnwrap(ledger.live?.yardDepth))
        }
        XCTAssertEqual(depths, [1, 2, 3])
        ledger = RunReducer.reduce(.tap, ledger).ledger
        let drift = try XCTUnwrap(ledger.live?.grid.tiles.first { $0.isDrift })
        ledger = RunReducer.reduce(.land(tileID: drift.id), ledger).ledger
        XCTAssertEqual(ledger.live?.phase, .sink)
        XCTAssertEqual(ledger.live?.yardDepth, 3)
        XCTAssertEqual(ledger.finished.last?.yardDepth, 3)
        XCTAssertEqual(ledger.live?.sinkMarks.last?.cause, .drift)
        XCTAssertEqual(ledger.bestDepth, 3)
    }

    func test_packedSnowSinksAndDoesNotAdvanceDepth() throws {
        var ledger = RunReducer.reduce(.beginRun(dayStamp: 20261022), .empty).ledger
        ledger = RunReducer.reduce(.tap, ledger).ledger
        let first = try XCTUnwrap(ledger.live?.targetTileID)
        ledger = RunReducer.reduce(.land(tileID: first), ledger).ledger
        let packed = try XCTUnwrap(ledger.live?.footMarks.first?.tileID)
        ledger.live?.phase = .arc
        ledger.live?.targetTileID = packed
        let sunk = RunReducer.reduce(.land(tileID: packed), ledger)
        XCTAssertEqual(sunk.ledger.live?.phase, .sink)
        XCTAssertEqual(sunk.ledger.live?.yardDepth, 1)
        XCTAssertEqual(sunk.ledger.live?.sinkMarks.last?.cause, .packedSnow)
    }

    func testDailyCourseChoicesAndFinish() throws {
        for day in 20261101...20261130 {
            var ledger = RunReducer.reduce(.beginRun(dayStamp: day), .empty).ledger
            let opening = try XCTUnwrap(ledger.live)
            XCTAssertEqual(opening.grid.tiles.map(\.isDrift), LiveRun.opening(dayStamp: day).grid.tiles.map(\.isDrift))
            XCTAssertTrue((6...12).contains(opening.par))
            while let live = ledger.live, !live.reachedShore {
                let tile = try XCTUnwrap(live.grid.tiles.filter { live.canReach($0) && $0.acceptsHop }.max { $0.column < $1.column })
                ledger = RunReducer.reduce(.jump(tile.id), ledger).ledger
                ledger = RunReducer.reduce(.land(tileID: tile.id), ledger).ledger
                XCTAssertEqual(ledger.live?.lane, tile.lane)
                XCTAssertEqual(ledger.live?.yardDepth, tile.column)
                XCTAssertEqual(ledger.live?.phase, .perch)
            }
            XCTAssertEqual(ledger.finished.count, 1)
            XCTAssertTrue(ledger.live?.reachedShore == true)
            XCTAssertEqual(ledger.landMarks.count, ledger.finished[0].landMarks.count)
            XCTAssertEqual(RunReducer.reduce(.beginRun(dayStamp: day), ledger).ledger.live?.yardDepth, 0)
        }
    }

    func testOldRunKeepsPerchAndInFlightTargetWhenCourseIsAdded() throws {
        var ledger = RunReducer.reduce(.beginRun(dayStamp: 20261130), .empty).ledger
        ledger.live?.shoreColumn = nil
        ledger.live?.grid = TileGrid(tiles: DriftSpawner.column(index: 0) + DriftSpawner.column(index: 1))
        ledger = RunReducer.reduce(.tap, ledger).ledger
        let target = try XCTUnwrap(ledger.live?.targetTileID)
        let oldData = try JSONEncoder().encode(ledger)
        var loaded = try RunLedger.decode(oldData)
        loaded.live?.prepareCourse()
        XCTAssertEqual(loaded.live?.targetTileID, target)
        loaded = RunReducer.reduce(.land(tileID: target), loaded).ledger
        XCTAssertEqual(loaded.live?.yardDepth, 1)
        XCTAssertNotNil(loaded.live?.grid.tiles.first(where: { $0.column == 12 }))
    }

    func testCrackedFloeAndUnreachableJump() throws {
        let opening = RunReducer.reduce(.beginRun(dayStamp: 20261130), .empty).ledger
        let live = try XCTUnwrap(opening.live)
        let far = try XCTUnwrap(live.grid.tiles.first { $0.column == 2 && $0.lane != live.lane })
        XCTAssertEqual(RunReducer.reduce(.jump(far.id), opening).ledger, opening)
        let crack = try XCTUnwrap(live.grid.tiles.first { live.canReach($0) && $0.isDrift })
        let airborne = RunReducer.reduce(.jump(crack.id), opening).ledger
        let lost = RunReducer.reduce(.land(tileID: crack.id), airborne).ledger
        XCTAssertEqual(lost.finished.count, 1)
        XCTAssertEqual(lost.live?.phase, .sink)
    }

    func test_emptyYardWritesFlurry() {
        let step = RunReducer.reduce(.tap, .empty)
        XCTAssertTrue(step.wroteFlurry)
        XCTAssertEqual(step.ledger.flurries.count, 1)
        XCTAssertNil(step.ledger.live)
        XCTAssertTrue(YardPresentation.project(step.ledger, recovery: nil).showsFlurry)
    }

    func test_earlyTapStaysPerched() throws {
        var ledger = RunReducer.reduce(.beginRun(dayStamp: 20261022), .empty).ledger
        ledger.live?.grid.tiles.removeAll { (1...2).contains($0.column) }
        ledger.live?.grid.tiles.append(contentsOf: DriftSpawner.column(index: 6))
        let step = RunReducer.reduce(.tap, ledger)
        XCTAssertEqual(step.ledger.live?.phase, .perch)
        XCTAssertEqual(step.ledger.live?.earlyMarks.count, 1)
        XCTAssertEqual(step.ledger.live?.hopMarks.count, 0)
        XCTAssertEqual(step.ledger.live?.yardDepth, 0)
        XCTAssertFalse(YardPresentation.project(step.ledger, recovery: nil).hopLive)
    }

    func test_tapDuringArcIsRefused() throws {
        var ledger = RunReducer.reduce(.beginRun(dayStamp: 20261022), .empty).ledger
        ledger = RunReducer.reduce(.tap, ledger).ledger
        let depth = try XCTUnwrap(ledger.live?.yardDepth)
        let hops = try XCTUnwrap(ledger.live?.hopMarks.count)
        let refused = RunReducer.reduce(.tap, ledger)
        XCTAssertTrue(refused.refused)
        XCTAssertEqual(refused.ledger.live?.phase, .arc)
        XCTAssertEqual(refused.ledger.live?.yardDepth, depth)
        XCTAssertEqual(refused.ledger.live?.hopMarks.count, hops)
        XCTAssertEqual(refused.ledger.live?.doubleMarks.count, 1)
        let again = RunReducer.reduce(.tap, refused.ledger)
        XCTAssertEqual(again.ledger.live?.yardDepth, depth)
        XCTAssertEqual(again.ledger.live?.phase, .arc)
    }

    func test_landWhilePerchedIsRefused() throws {
        let ledger = RunReducer.reduce(.beginRun(dayStamp: 20261022), .empty).ledger
        let tile = try XCTUnwrap(ledger.live?.grid.tiles.first?.id)
        let step = RunReducer.reduce(.land(tileID: tile), ledger)
        XCTAssertTrue(step.refused)
        XCTAssertEqual(step.ledger.live?.phase, .perch)
        XCTAssertEqual(step.ledger.live?.yardDepth, 0)
        XCTAssertTrue(step.ledger.landMarks.isEmpty)
    }

    func test_foldOnlyUsesPerchArcSink() throws {
        var ledger = RunReducer.reduce(.beginRun(dayStamp: 20261022), .empty).ledger
        XCTAssertEqual(ledger.live?.phase, .perch)
        ledger = RunReducer.reduce(.tap, ledger).ledger
        XCTAssertEqual(ledger.live?.phase, .arc)
        let target = try XCTUnwrap(ledger.live?.targetTileID)
        ledger = RunReducer.reduce(.land(tileID: target), ledger).ledger
        XCTAssertEqual(ledger.live?.phase, .perch)
        let face = YardPresentation.project(ledger, recovery: nil)
        XCTAssertEqual(face.phase, ledger.live?.phase)
        XCTAssertEqual(face.yardDepth, ledger.live?.yardDepth)
        XCTAssertEqual(face.bestDepth, ledger.bestDepth)
    }

    func test_persistenceRoundTrip() async throws {
        let store = RunLedgerStore(directory: directory, defaults: defaults, seedPolicy: .never)
        await store.load()
        store.apply(.beginRun(dayStamp: 20261022))
        store.apply(.tap)
        let target = try XCTUnwrap(store.ledger.live?.targetTileID)
        store.apply(.land(tileID: target))
        await store.flush()

        let reloaded = RunLedgerStore(directory: directory, defaults: defaults, seedPolicy: .never)
        await reloaded.load()
        XCTAssertEqual(reloaded.ledger.live?.yardDepth, 1)
        XCTAssertEqual(reloaded.ledger.live?.phase, .perch)
        XCTAssertEqual(reloaded.ledger.live?.hopMarks.count, 1)
        XCTAssertEqual(reloaded.ledger.live?.landMarks.count, 1)
        XCTAssertEqual(reloaded.ledger.schemaVersion, 1)
        XCTAssertEqual(reloaded.ledger.bestDepth, store.ledger.bestDepth)
        XCTAssertNotNil(defaults.data(forKey: RunLedgerStore.ledgerKey))
    }

    func test_corruptFileFallsBackToBackup() async throws {
        let store = RunLedgerStore(directory: directory, defaults: defaults, seedPolicy: .never)
        await store.load()
        store.apply(.beginRun(dayStamp: 20261022))
        await store.flush()
        let url = directory.appendingPathComponent("ledger.json")
        try Data("not-json".utf8).write(to: url, options: .atomic)
        let reloaded = RunLedgerStore(directory: directory, defaults: defaults, seedPolicy: .never)
        await reloaded.load()
        XCTAssertEqual(reloaded.ledger.live?.phase, .perch)
        XCTAssertEqual(reloaded.recoveryMessage, "Recovered the last saved yard.")
    }
}

extension PowderyardTests {
    func testWindAndGatesChangeLegalMovesAndUndo() {
        let wind = FeatherTrail.all[6]
        let windPath = [wind.start, 11]
        XCTAssertFalse(wind.canMove(to: 10, after: windPath))
        XCTAssertTrue(wind.canMove(to: 15, after: windPath))
        let night = FeatherTrail.all[10]
        XCTAssertFalse(night.canMove(to: 2, after: [13, 9, 5, 1]))
        XCTAssertTrue(night.canMove(to: 2, after: [13, 9, 10, 6, 5, 1]))
        XCTAssertFalse(night.hasLantern(on: [13, 9]))
    }

    func testTrailAwardsRequireDistinctVerifiedScores() {
        let first = FieldAward.trails(["0": 5])
        XCTAssertEqual(first.filter(\.earned).map(\.id), ["nest"])
        var scores = Dictionary(uniqueKeysWithValues: FeatherTrail.all.indices.map { (String($0), FeatherTrail.all[$0].par) })
        XCTAssertTrue(FieldAward.trails(scores).allSatisfy(\.earned))
        XCTAssertEqual(FieldAward.newlyEarned(before: first, after: first).count, 0)
        scores.removeValue(forKey: "17")
        XCTAssertFalse(FieldAward.trails(scores).first { $0.id == "atlas" }!.earned)
        XCTAssertEqual(FieldAward.trails(scores).first { $0.id == "summit" }!.progress, 3)
    }

    func testLakeAwardsSurviveArchiveAndDoNotCreditFailuresOrDuplicateDays() throws {
        var ledger = RunReducer.reduce(.beginRun(dayStamp: 20261130), .empty).ledger
        let run = try XCTUnwrap(ledger.live)
        var route: [[SnowTile]] = [[]]
        while let path = route.first, path.last?.column != run.shoreColumn {
            route = route.flatMap { path -> [[SnowTile]] in
                let column = path.last?.column ?? 0
                let lane = path.last?.lane ?? run.lane
                return run.grid.tiles.filter { $0.acceptsHop && ($0.column == column + 1 || ($0.column == column + 2 && $0.lane == lane)) }.map { path + [$0] }
            }
            if let solution = route.first(where: { $0.last?.column == run.shoreColumn }) { route = [solution]; break }
        }
        let path = try XCTUnwrap(route.first)
        XCTAssertEqual(path.count, run.par)
        for tile in path {
            ledger = RunReducer.reduce(.jump(tile.id), ledger).ledger
            ledger = RunReducer.reduce(.land(tileID: tile.id), ledger).ledger
        }
        XCTAssertEqual(ledger.finished.last?.coursePar, path.count)
        ledger = try RunLedger.decode(JSONEncoder().encode(ledger))
        var awards = FieldAward.lake(ledger)
        XCTAssertTrue(awards.first { $0.id == "survey" }!.earned)
        XCTAssertTrue(awards.first { $0.id == "shore" }!.earned)
        ledger.finished += ledger.finished
        awards = FieldAward.lake(ledger)
        XCTAssertEqual(awards.first { $0.id == "return" }!.progress, 1)
        XCTAssertTrue(FieldAward.lake(SimulatorSeed.make(now: Date())).allSatisfy { !$0.earned })
    }

    func testEveryTrailHasAReachableParWithoutReusingSnow() {
        for board in FeatherTrail.all {
            var frontier = [[board.start]]
            var shortest: Int?
            for moves in 0...board.par {
                if frontier.contains(where: { board.cells[$0.last!] == "E" }) {
                    shortest = moves
                    break
                }
                frontier = frontier.flatMap { path in
                    board.cells.indices.compactMap { tile in
                        board.canMove(to: tile, after: path) ? path + [tile] : nil
                    }
                }
            }
            XCTAssertEqual(shortest, board.par, board.name)
        }
    }
}
