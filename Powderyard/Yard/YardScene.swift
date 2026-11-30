import SpriteKit
import UIKit

/// SpriteKit snow lane. The only custom-rendered surface. Three layers, 60 fps.
final class YardScene: SKScene, @unchecked Sendable {
    var onHop: (() -> Void)?
    var onLand: ((UUID) -> Void)?
    var onRefuse: (() -> Void)?
    var playInsets = UIEdgeInsets.zero

    private let horizon = ParallaxLayerNode(factor: 0.35)
    private let lane = SKNode()
    private let feather = ParallaxLayerNode(factor: 0)
    private let chicken = SKNode()
    private var tiles: [SnowTile] = []
    private var highlightID: UUID?
    private var chickenColumn = 0
    private var phase: PowderPhase?
    private var targetID: UUID?
    private var flakeCount = 8
    private var signature = ""
    private var playedToken = -1
    private var hopping = false
    private var hopFrom: CGFloat = 0
    private var hopTo: CGFloat = 0
    private var hopStart: TimeInterval = 0
    private var landingID: UUID?
    private var lastTime: TimeInterval = 0
    private var displayColumn: CGFloat = 0
    private var laidOutSize = CGSize.zero

    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .resizeFill
        anchorPoint = .zero
        backgroundColor = CabinetColor.bg
        horizon.zPosition = 0
        lane.zPosition = 10
        chicken.zPosition = 20
        feather.zPosition = 30
        addChild(horizon)
        addChild(lane)
        addChild(chicken)
        addChild(feather)
        drawChicken()
        drawFirs()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    func apply(_ chrome: YardChrome) {
        phase = chrome.phase
        targetID = chrome.targetID
        highlightID = chrome.highlightID
        chickenColumn = chrome.chickenColumn
        let nextFlakes = chrome.flakes == 0 ? 8 : (chrome.flakes == 1 ? 16 : 24)
        if nextFlakes != flakeCount {
            flakeCount = nextFlakes
            rebuildFlakes()
        }
        let nextSignature = chrome.tiles.map { "\($0.id.uuidString):\($0.footprintAge):\($0.isDrift)" }.joined(separator: "|")
        tiles = chrome.tiles
        if nextSignature != signature || laidOutSize != size {
            signature = nextSignature
            rebuildColumns()
        }
        if chrome.hopToken != playedToken, chrome.phase == .arc, let target = chrome.targetID {
            playedToken = chrome.hopToken
            beginHop(toward: target)
        } else if !hopping {
            displayColumn = CGFloat(chrome.chickenColumn)
            place(lift: 0)
        }
    }

    func noteLayout() {
        guard size.width > 1, size.height > 1 else { return }
        if laidOutSize != size {
            laidOutSize = size
            rebuildColumns()
            rebuildFlakes()
            drawFirs()
        }
        if !hopping {
            displayColumn = CGFloat(chickenColumn)
            place(lift: 0)
        }
    }

    override func update(_ currentTime: TimeInterval) {
        if lastTime == 0 { lastTime = currentTime }
        let delta = min(0.05, currentTime - lastTime)
        lastTime = currentTime
        if hopping {
            let elapsed = currentTime - hopStart
            let raw = min(1, elapsed / 0.28)
            let eased = raw * raw * (3 - 2 * raw)
            displayColumn = hopFrom + (hopTo - hopFrom) * CGFloat(eased)
            let lift = UIAccessibility.isReduceMotionEnabled ? 0 : sin(CGFloat(raw) * .pi) * Cabinet.block
            place(lift: lift)
            if raw >= 1 {
                hopping = false
                let landing = landingID
                landingID = nil
                displayColumn = hopTo
                place(lift: 0)
                if let landing {
                    emit { self.onLand?(landing) }
                }
            }
        }
        if UIAccessibility.isReduceMotionEnabled == false {
            stepFlakes(delta: delta)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)
        let hit = tileID(at: point)
        switch phase {
        case .perch:
            emit { self.onHop?() }
        case .arc:
            if let hit {
                hopping = false
                landingID = nil
                emit { self.onLand?(hit) }
            } else {
                emit { self.onRefuse?() }
            }
        case .sink, nil:
            break
        }
    }

    private func beginHop(toward tileID: UUID) {
        guard let column = tiles.first(where: { $0.id == tileID })?.column else { return }
        landingID = tileID
        hopFrom = displayColumn
        hopTo = CGFloat(column)
        hopStart = lastTime == 0 ? CACurrentMediaTime() : lastTime
        if UIAccessibility.isReduceMotionEnabled {
            hopping = false
            displayColumn = hopTo
            chicken.alpha = 0
            place(lift: 0)
            chicken.run(.fadeIn(withDuration: 0.2))
            let landing = landingID
            landingID = nil
            if let landing {
                emit { self.onLand?(landing) }
            }
            return
        }
        hopping = true
        puff()
    }

    private func place(lift: CGFloat) {
        guard size.width > 1 else { return }
        let metrics = metricsNow()
        let worldX = CGFloat(displayColumn) * metrics.stride + metrics.cell / 2
        lane.position = CGPoint(x: size.width * 0.32 - worldX, y: 0)
        let laneY = metrics.laneY(0)
        chicken.position = CGPoint(x: size.width * 0.32, y: laneY + lift)
        horizon.follow(scrollX: lane.position.x, y: metrics.freeTop - Cabinet.unit)
        feather.position = .zero
    }

    private func rebuildColumns() {
        lane.removeAllChildren()
        guard size.width > 1 else { return }
        let metrics = metricsNow()
        let columns = Set(tiles.map(\.column)).sorted()
        for column in columns {
            let node = DriftColumnNode(
                column: column,
                tiles: tiles,
                highlightID: highlightID,
                side: metrics.cell,
                laneY: metrics.laneY
            )
            node.position = CGPoint(x: CGFloat(column) * metrics.stride + metrics.cell / 2, y: 0)
            lane.addChild(node)
        }
        laidOutSize = size
    }

    private func metricsNow() -> (cell: CGFloat, stride: CGFloat, freeTop: CGFloat, laneY: (Int) -> CGFloat) {
        let freeTop = size.height - playInsets.top - Cabinet.pad
        let freeBottom = playInsets.bottom + Cabinet.pad
        let freeHeight = max(Cabinet.hit * 3, freeTop - freeBottom)
        let cell = min(Cabinet.unit * 10, freeHeight / 3.4)
        let stride = cell + Cabinet.pad
        let laneHeight = freeHeight / 3
        let laneY: (Int) -> CGFloat = { lane in
            freeBottom + (CGFloat(2 - lane) + 0.5) * laneHeight
        }
        return (cell, stride, freeTop, laneY)
    }

    private func drawFirs() {
        horizon.removeAllChildren()
        let metrics = metricsNow()
        var x: CGFloat = -400
        var index = 0
        while x < 2400 {
            let height = CGFloat(70 + (index % 4) * 16)
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 28, y: height))
            path.addLine(to: CGPoint(x: 56, y: 0))
            path.close()
            let fir = SKShapeNode(path: path.cgPath)
            fir.fillColor = CabinetColor.surface
            fir.strokeColor = CabinetColor.muted
            fir.lineWidth = Cabinet.hairline
            fir.position = CGPoint(x: x, y: 0)
            horizon.addChild(fir)
            x += 72
            index += 1
        }
        horizon.follow(scrollX: lane.position.x, y: metrics.freeTop - Cabinet.unit)
    }

    private func drawChicken() {
        chicken.removeAllChildren()
        let body = SKShapeNode(ellipseOf: CGSize(width: 36, height: 28))
        body.fillColor = CabinetColor.ink
        body.strokeColor = .clear
        let head = SKShapeNode(circleOfRadius: 10)
        head.fillColor = CabinetColor.ink
        head.strokeColor = .clear
        head.position = CGPoint(x: 16, y: 14)
        let beak = SKShapeNode(path: {
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 14, y: 4))
            path.addLine(to: CGPoint(x: 0, y: 8))
            path.close()
            return path.cgPath
        }())
        beak.fillColor = CabinetColor.accent
        beak.strokeColor = .clear
        beak.position = CGPoint(x: 24, y: 10)
        chicken.addChild(body)
        chicken.addChild(head)
        chicken.addChild(beak)
    }

    private func rebuildFlakes() {
        feather.removeAllChildren()
        guard size.width > 1, size.height > 1 else { return }
        for index in 0..<flakeCount {
            let flake = SKShapeNode(circleOfRadius: index.isMultiple(of: 3) ? 3 : 2)
            flake.fillColor = CabinetColor.ink.withAlphaComponent(0.85)
            flake.strokeColor = .clear
            flake.position = CGPoint(
                x: CGFloat((index * 97) % Int(max(size.width, 1))),
                y: CGFloat((index * 53) % Int(max(size.height, 1)))
            )
            flake.name = "flake"
            feather.addChild(flake)
        }
    }

    private func stepFlakes(delta: TimeInterval) {
        guard size.height > 1 else { return }
        for node in feather.children {
            node.position.y -= CGFloat(delta) * (28 + (node.position.x.truncatingRemainder(dividingBy: 20)))
            node.position.x += CGFloat(delta) * 8
            if node.position.y < 0 {
                node.position.y = size.height
            }
            if node.position.x > size.width {
                node.position.x = 0
            }
        }
    }

    private func puff() {
        let origin = chicken.position
        for index in 0..<6 {
            let dot = SKShapeNode(circleOfRadius: 3)
            dot.fillColor = CabinetColor.ink
            dot.strokeColor = .clear
            dot.position = origin
            dot.zPosition = 25
            addChild(dot)
            let spread = CGFloat(index - 3) * Cabinet.unit
            let move = SKAction.moveBy(x: spread, y: Cabinet.pad, duration: 0.28)
            let fade = SKAction.fadeOut(withDuration: 0.28)
            dot.run(.sequence([.group([move, fade]), .removeFromParent()]))
        }
    }

    private func tileID(at point: CGPoint) -> UUID? {
        for node in nodes(at: point) {
            var current: SKNode? = node
            while let cursor = current {
                if let tile = cursor as? GapTileNode {
                    return tile.tileID
                }
                current = cursor.parent
            }
        }
        return nil
    }

    private func emit(_ body: @escaping () -> Void) {
        DispatchQueue.main.async {
            MainActor.assumeIsolated(body)
        }
    }
}
