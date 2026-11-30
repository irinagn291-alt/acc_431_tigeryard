import Foundation

/// Calendar day stamped on every run and mark, as YYYYMMDD from the start of that day.
enum DayStamp {
    static func yyyymmdd(_ date: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: date)
        let parts = calendar.dateComponents([.year, .month, .day], from: start)
        let year = parts.year ?? 0
        let month = parts.month ?? 0
        let day = parts.day ?? 0
        return year * 10_000 + month * 100 + day
    }
}
