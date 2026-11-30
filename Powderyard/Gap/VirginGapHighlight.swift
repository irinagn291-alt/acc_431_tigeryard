import SpriteKit
import UIKit

/// Accent ring on the one cell that can take the hop. Colour is paired with the word Fresh.
final class VirginGapHighlight: SKShapeNode {
    static func ring(side: CGFloat) -> VirginGapHighlight {
        let node = VirginGapHighlight()
        let pad = Cabinet.unit
        let height = side * 0.72
        let rect = CGRect(
            x: -side / 2 - pad,
            y: -height / 2 - pad,
            width: side + pad * 2,
            height: height + pad * 2
        )
        node.path = UIBezierPath(roundedRect: rect, cornerRadius: Cabinet.chip).cgPath
        node.fillColor = .clear
        node.strokeColor = CabinetColor.accent
        node.lineWidth = Cabinet.stroke
        node.zPosition = 3
        node.name = "fresh-ring"
        return node
    }

    override init() {
        super.init()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}
