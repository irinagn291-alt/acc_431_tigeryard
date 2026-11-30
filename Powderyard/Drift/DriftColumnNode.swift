import SpriteKit
import UIKit

/// One column of snow cells, built from the live grid.
final class DriftColumnNode: SKNode {
    let column: Int

    init(column: Int, tiles: [SnowTile], highlightID: UUID?, side: CGFloat, laneY: (Int) -> CGFloat) {
        self.column = column
        super.init()
        for tile in tiles where tile.column == column {
            let node = GapTileNode(tile: tile, highlighted: tile.id == highlightID, side: side)
            node.position = CGPoint(x: 0, y: laneY(tile.lane))
            addChild(node)
        }
    }

    required init?(coder: NSCoder) {
        column = 0
        super.init(coder: coder)
    }
}
