import SpriteKit
import UIKit

/// One snow cell. A bright cell accepts the hop. A ridge or packed cell does not.
final class GapTileNode: SKNode {
    let tileID: UUID

    init(tile: SnowTile, highlighted: Bool, side: CGFloat) {
        tileID = tile.id
        super.init()
        name = "tile-\(tile.id.uuidString)"
        let height = side * 0.72
        let rect = CGRect(x: -side / 2, y: -height / 2, width: side, height: height)
        let shape = SKShapeNode(path: UIBezierPath(roundedRect: rect, cornerRadius: Cabinet.chip).cgPath)
        shape.lineWidth = Cabinet.hairline
        if tile.isDrift {
            shape.fillColor = CabinetColor.surface
            shape.strokeColor = CabinetColor.muted
        } else if tile.footprintAge > 0 {
            shape.fillColor = CabinetColor.bg
            shape.strokeColor = CabinetColor.muted
        } else {
            shape.fillColor = CabinetColor.surface
            shape.strokeColor = highlighted ? CabinetColor.accent : CabinetColor.muted
        }
        shape.zPosition = 1
        addChild(shape)
        if highlighted {
            addChild(VirginGapHighlight.ring(side: side))
        }
        let label = SKLabelNode(fontNamed: DesignTokens.fontFamily)
        label.text = NSLocalizedString(tile.isDrift ? "Ridge" : (tile.footprintAge > 0 ? "Packed" : "Fresh"), comment: "")
        label.fontSize = max(13, side * 0.18)
        label.fontColor = CabinetColor.ink
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 4
        addChild(label)
    }

    required init?(coder: NSCoder) {
        tileID = UUID()
        super.init(coder: coder)
    }
}
