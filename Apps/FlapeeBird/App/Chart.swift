#if DEBUG
import SpriteKit
import UIKit

final class Chart: SKScene {
    private let mint = UIColor(red: 0.33, green: 0.95, blue: 0.81, alpha: 1)
    private var clock = SKLabelNode()
    private var readout = SKLabelNode()
    private var dot = SKShapeNode()
    private var start: TimeInterval?
    private var frames = 0

    func resetClock() {
        start = nil
        frames = 0
    }
    override func update(_ t: TimeInterval) {
        guard let start = start else { self.start = t; return }
        frames += 1
        let dt = t - start
        if dt >= 0.5 {
            clock.text = String(format: "%.1f fps    %.2f ms / frame", Double(frames)/dt, dt*1000/Double(frames))
            resetClock()
        }
    }

    func layout(_ bounds: CGSize, _ inset: UIEdgeInsets, _ screen: UIScreen) {
        size = bounds
        removeAllChildren()
        backgroundColor = UIColor(red: 0.04, green: 0.10, blue: 0.19, alpha: 1)
        let w = size.width, h = size.height
        let safe = CGRect(x: inset.left, y: inset.bottom, width: w-inset.left-inset.right,
                          height: h-inset.top-inset.bottom)
        let unit = min(safe.width/26, safe.height/46)
        func draw(_ node: SKShapeNode, _ color: UIColor) {
            node.strokeColor = color
            addChild(node)
        }
        @discardableResult
        func label(_ title: String, _ y: CGFloat, _ factor: CGFloat = 1) -> SKLabelNode {
            let node = SKLabelNode(fontNamed: "Menlo-Bold")
            node.fontSize = unit * factor
            node.fontColor = factor > 1 ? mint : .white
            node.position = CGPoint(x: safe.midX, y: y)
            node.text = title
            addChild(node)
            return node
        }
        let grid = CGMutablePath()
        for i in -Int(5*h/w)-1...Int(5*h/w)+1 {
            let d = CGFloat(i)*w/10
            grid.move(to: CGPoint(x: w/2+d, y: 0))
            grid.addLine(to: CGPoint(x: w/2+d, y: h))
            grid.move(to: CGPoint(x: 0, y: h/2+d))
            grid.addLine(to: CGPoint(x: w, y: h/2+d))
        }
        draw(SKShapeNode(path: grid), mint.withAlphaComponent(0.11))
        draw(SKShapeNode(rect: safe.insetBy(dx: 1, dy: 1)), mint)
        let r = CGFloat(probeDistance(Double(w), 0.2))
        let box = CGRect(x: w/2-r, y: h/2-r, width: 2*r, height: 2*r)
        draw(SKShapeNode(rect: box), .white)
        draw(SKShapeNode(ellipseIn: box), mint)
        let origin = SKShapeNode(circleOfRadius: 4)
        origin.position = CGPoint(x: w/2, y: h/2)
        origin.fillColor = mint
        draw(origin, mint)
        label("0,0   /   +Y ↑   +X →", h/2-r-2*unit)
        let top = safe.maxY
        label("DISPLAY  /  01", top-3*unit, 1.4)
        label(String(format: "%.0f × %.0f pt   @%.1fx   %d Hz max", w,h,screen.scale,screen.maximumFramesPerSecond), top-5*unit)
        label(String(format: "SAFE   T%.1f  R%.1f  B%.1f  L%.1f", inset.top,inset.right,inset.bottom,inset.left), top-7*unit)
        clock = label("Sampling frames…", top-9*unit)
        label(String(format: "Grid 0.1   C radius %.1f pt",r), top-11*unit)
        label("TOUCH  /  WORLD", safe.minY+9*unit, 1.2)
        readout = label("", safe.minY+6.5*unit)
        readout.numberOfLines = 3
        readout.verticalAlignmentMode = .top
        dot = SKShapeNode(circleOfRadius: 8)
        dot.lineWidth = 2
        draw(dot, .orange)
        inspect(CGPoint(x: w*0.7, y: h/2))
    }

    private func inspect(_ p: CGPoint) {
        let map = WorldMap(size: size)
        let q = map.world(p), back = map.screen(q)
        dot.position = CGPoint(x: back.x, y: size.height-back.y)
        readout.text = String(format: "Point   %7.2f  %7.2f\nWorld   %7.4f  %7.4f\nReturn  %7.2f  %7.2f", p.x,p.y,q.x,q.y,back.x,back.y)
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first { inspect(touch.location(in: view)) }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesBegan(touches, with: event)
    }
}
#endif
