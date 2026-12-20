import SpriteKit

// GBDemoLevel prop sizes and FlapeeBirdScreen generation, in screen widths.
final class Scenery {
    private struct Layer {
        let name: String, widths: [Double]
        var size: Double
        let interval: ClosedRange<Double>, speed: Double
        var next = 0.0
        var bag: [Int] = []
        mutating func select() -> (SKSpriteNode, Double) {
            if bag.isEmpty { bag = widths.indices.shuffled() }
            let index = bag.removeLast()
            let node = SKSpriteNode(imageNamed: "\(name)_\(index+1)")
            let width = size * widths[index] / widths[0]
            node.size = CGSize(width: width*400, height: 400*width*node.size.height/node.size.width)
            return (node, width)
        }
    }
    private var layers = [
        Layer(name: "mountain", widths: [401,283,289,183,199,358], size: 0.4, interval: -0.15 ... -0.05, speed: 0.2),
        Layer(name: "tree", widths: [513,341,1029,543,929,425,469,300], size: 0.4, interval: -0.25...0.15, speed: 0.5),
        Layer(name: "bush", widths: [201,195,181,149,149,165,173,53,114], size: 0.15, interval: -0.12...0, speed: 0.9),
        Layer(name: "ground_tile", widths: [1,1], size: 1, interval: 0...0, speed: 1)
    ]
    private var clouds = Layer(name: "cloud", widths: [307,292,292,292], size: 1, interval: 0...0, speed: 0.1)
    private var nextCloud = 0.0
    private var props: [(node: SKSpriteNode, x: Double, y: Double, speed: Double, drift: Double)] = []

    func clear() {
        props.forEach { $0.node.removeFromParent() }
        props.removeAll()
        for i in layers.indices { layers[i].next = 0 }
        nextCloud = 0
    }

    func render(in world: SKNode, groundParent: SKNode, camera: Double, time: Double, floor: CGFloat) {
        for i in layers.indices {
            var layer = layers[i]
            while layer.next <= 1 + camera*layer.speed {
                let (node,width) = layer.select()
                let ground = layer.name == "ground_tile"
                node.anchorPoint.y = ground ? 1 : 0
                node.zPosition = [1,3,4,6][i]
                if !ground && Bool.random() { node.xScale = -1 }
                if i == 1 || i == 2 { sway(node, tree: i == 1) }
                (ground ? groundParent : world).addChild(node)
                props.append((node,layer.next+width/2,ground ? 0 : -6,layer.speed,0))
                layer.next += width + Double.random(in: layer.interval)
            }
            layers[i] = layer
        }
        if time >= nextCloud {
            clouds.size = .random(in: 0.25...0.30)
            let (node,width) = clouds.select()
            node.zPosition = 2
            if Bool.random() { node.xScale = -1 }
            world.addChild(node)
            let phase = CGFloat.random(in: 0...1)
            let move = SKAction.customAction(withDuration: 2.5) { node, t in
                guard let cloud = node as? SKSpriteNode else { return }
                let u = (phase+t/2.5).truncatingRemainder(dividingBy: 1)
                let v = u < 0.4 ? u/0.8 : (1-u)/1.2
                cloud.anchorPoint.x = 0.5 - cloud.xScale*(0.2+0.2*cos(2 * .pi*v))
            }
            node.run(.repeatForever(move))
            let drift = Double.random(in: 0.1...0.3)
            props.append((node,1+width+camera*0.1+time*drift,.random(in: 240...720),0.1,drift))
            nextCloud = time + .random(in: 1.5...1.8)
        }
        props.removeAll { prop in
            let x = (prop.x-camera*prop.speed-time*prop.drift)*400
            prop.node.position = CGPoint(x: x, y: floor+prop.y)
            if x + prop.node.size.width/2 >= 0 { return false }
            prop.node.removeFromParent()
            return true
        }
    }
}

// GBDemoLevel's four bottom-anchored ShearAnim envelopes.
private func sway(_ node: SKSpriteNode, tree: Bool) {
    let variant = (tree ? 0 : 2) + Int.random(in: 0...1)
    let seconds = [9.0,7,2.5,4.5][variant]
    let cycles = [6.0,4,4,5][variant]
    let amplitudes: [[(Double,Double)]] = [
        [(0,0),(0.3,0.03),(0.8,0.01),(1,0)],
        [(0,0),(0.2,0.015),(0.5,0),(0.9,0.03),(1,0)],
        [(0,0.09),(0.3,0.01),(1,0.12)],
        [(0,0.06),(0.3,0.01),(0.8,0.12),(1,0.06)]
    ]
    let phase = Double.random(in: 0...1)
    let aspect = node.size.height/node.size.width
    let action = SKAction.customAction(withDuration: seconds) { target, t in
        let u = (phase + t/seconds).truncatingRemainder(dividingBy: 1)
        let knots = amplitudes[variant]
        guard let i = knots.firstIndex(where: { $0.0 > u }), i > 0 else { return }
        let a = knots[i-1], b = knots[i]
        let amp = a.1 + (b.1-a.1)*(u-a.0)/(b.0-a.0)
        let base = tree ? -0.03*min(u/0.2,1,(1-u)/(variant == 0 ? 0.8 : 0.2)) : -0.12
        let shear = base + amp*sin(2 * .pi*cycles*u)
        let dx = Float(aspect*shear*target.xScale)
        (target as? SKSpriteNode)?.warpGeometry = SKWarpGeometryGrid(columns: 1, rows: 1,
            destinationPositions: [SIMD2(0,0), SIMD2(1,0), SIMD2(dx,1), SIMD2(1+dx,1)])
    }
    node.run(.repeatForever(action))
}
