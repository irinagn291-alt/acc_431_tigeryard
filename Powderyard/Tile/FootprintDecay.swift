import Foundation

/// Ages FootMarks after each departure. A tile with age above zero no longer accepts a hop.
enum FootprintDecay {
    static let fadeTTL = 3

    static func stampDeparture(
        tileID: UUID,
        grid: inout TileGrid,
        marks: inout [FootMark],
        dayStamp: Int
    ) {
        for index in marks.indices {
            marks[index].age += 1
            if var tile = grid.tile(marks[index].tileID) {
                tile.footprintAge = marks[index].age
                grid.update(tile)
            }
        }
        let mark = FootMark(
            id: UUID(),
            tileID: tileID,
            fadeTTL: fadeTTL,
            age: 1,
            dayStamp: dayStamp
        )
        marks.append(mark)
        if var tile = grid.tile(tileID) {
            tile.footprintAge = 1
            grid.update(tile)
        }
    }
}
