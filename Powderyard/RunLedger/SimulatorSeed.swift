import Foundation

/// Four finished sinks plus a live Perch whose next virgin gap is already in range.
enum SimulatorSeed {
    static func make(now: Date, calendar: Calendar = .current) -> RunLedger {
        let today = DayStamp.yyyymmdd(now, calendar: calendar)
        let depths = [4, 6, 3, 9]
        let finished: [FinishedRun] = depths.enumerated().map { offset, depth in
            let id = UUID()
            let day = day(offsetFrom: now, daysAgo: depths.count - offset, calendar: calendar)
            let hop = HopMark(id: UUID(), runID: id, fromColumn: 0, toColumn: 1, dayStamp: day)
            let land = LandMark(id: UUID(), runID: id, tileID: UUID(), column: depth, depthAfter: depth, dayStamp: day)
            let sink = SinkMark(
                id: UUID(),
                runID: id,
                tileID: UUID(),
                column: depth,
                cause: offset.isMultiple(of: 2) ? .drift : .packedSnow,
                dayStamp: day
            )
            return FinishedRun(
                id: id,
                dayStamp: day,
                yardDepth: depth,
                hopMarks: [hop],
                landMarks: [land],
                sinkMarks: [sink]
            )
        }
        return RunLedger(
            schemaVersion: RunLedger.currentSchema,
            finished: finished,
            live: LiveRun.opening(dayStamp: today),
            flurries: [],
            onboardingComplete: true
        )
    }

    private static func day(offsetFrom now: Date, daysAgo: Int, calendar: Calendar) -> Int {
        let shifted = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
        return DayStamp.yyyymmdd(shifted, calendar: calendar)
    }
}
