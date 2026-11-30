import SpriteKit
import UIKit

/// Back layer of the lane. It scrolls slower than the snow.
final class ParallaxLayerNode: SKNode {
    let factor: CGFloat

    init(factor: CGFloat) {
        self.factor = factor
        super.init()
    }

    required init?(coder: NSCoder) {
        factor = 1
        super.init(coder: coder)
    }

    func follow(scrollX: CGFloat, y: CGFloat) {
        position = CGPoint(x: scrollX * factor, y: y)
    }
}
