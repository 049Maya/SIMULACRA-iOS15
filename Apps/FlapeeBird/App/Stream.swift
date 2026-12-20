import SpriteKit

// PissEffect.updatePosition. Coordinates remain in world units until mesh submission.
final class BirdStream {
    private struct Sample {
        var p, v: SIMD2<Double>
        var width, phase: Double
        var crossed = false
    }
    private var samples: [Sample] = []
    private var active = false, pulse = false
    private var change = 0.0, blink = 0.0, flow = 0.0, lastHit = -1.0
    private var lastPoint = SIMD2<Double>.zero
    let root = SKNode()
    private let ribbon = SKSpriteNode(imageNamed: "piss")
    private let offset = SKUniform(name: "u_flow", float: 0)
    private let length = SKUniform(name: "u_length", float: 0)

    init() {
        root.zPosition = 5
        ribbon.anchorPoint = .zero
        ribbon.isHidden = true
        ribbon.shader = SKShader(source: """
            void main() {
                vec2 uv = vec2(v_tex_coord.x, 1.0-fract(u_flow + (1.0-v_tex_coord.y)*u_length));
                gl_FragColor = texture2D(u_texture, uv);
            }
            """, uniforms: [offset, length])
        root.addChild(ribbon)
    }

    private var boostUntil = 0.0, boostSpeed = 0.0

    func clear(reviving: Bool = false) {
        samples.removeAll(keepingCapacity: true)
        if reviving { active = false; pulse = false }
        boostUntil = 0
        change = 0
        blink = 0
        lastHit = -1
        lastPoint = .zero
        ribbon.isHidden = true
        for node in root.children where node !== ribbon { node.removeFromParent() }
    }

    func flap() { pulse = false }

    func update(time: Double, dt: Double, camera: Double, y: Double, rotation: Double,
                death: Double?, ground: Double, boost: Bool, force: Bool) -> Bool {
        var crossed = false
        if boost && time >= boostUntil {
            let pick = Double.random(in: 0..<6.9)
            let pair = pick < 1.7 ? (2.5, 1.7) : pick < 3.8 ? (2.2, 2.1) :
                pick < 4.2 ? (2.9, 0.4) : pick < 5.4 ? (1.8, 1.2) : (3.1, 0.3)
            boostSpeed = pair.0
            boostUntil = time + pair.1
        }
        if force { active = true; change = time }
        else if time >= change {
            active.toggle()
            change = time + .random(in: active ? 0.2...1 : 0.3...0.8)
        }
        if time >= blink {
            pulse.toggle()
            blink = time + .random(in: pulse ? 0.1...0.4 : 0.05...0.1)
        }
        if death != nil { active = true }
        let pick = Int.random(in: 0..<16)
        let base = pick < 10 ? 0.015 : (pick < 15 ? 0.01 : 0.025)
        let width = active && pulse ? base + 0.005*sin(2 * .pi*time/0.09) : 0
        let angle = death == nil ? -rotation - .pi/18 : rotation
        let speed = (boost ? boostSpeed : death == nil ? 0.5 : 2.1) + 0.15 + 0.3*sin(2 * .pi*time)
        let head = Sample(p: SIMD2(camera-0.022, y-0.035),
                          v: SIMD2(cos(angle), sin(angle))*speed, width: width, phase: time)
        if samples.isEmpty { samples = [head, head]; return false }
        samples[0].p = head.p
        samples[0].v = head.v
        samples[0].width = width
        if simd_distance(head.p, samples[1].p) > 0.005 {
            samples.insert(head, at: 0)
            if samples.count > 50 { samples.removeLast() }
        }
        var i = 1
        while i < samples.count {
            let a = samples[i-1], b = samples[i]
            if simd_distance(a.p,b.p) > 0.115 {
                let v = SIMD2((a.v.x+b.v.x)/2, max(a.v.y,b.v.y))
                samples.insert(Sample(p: (a.p+b.p)/2, v: v, width: (a.width+b.width)/2,
                                      phase: (a.phase+b.phase)/2, crossed: a.crossed || b.crossed), at: i)
                if samples.count > 50 { samples.removeLast() }
            }
            i += 1
        }
        let allowed = time-lastHit > 0.05
        for index in samples.indices {
            var s = samples[index]
            if index > 0 {
                s.v.y -= 5.5*dt
                s.p += s.v*dt
                s.phase += dt*0.4
            }
            if !s.crossed && s.width > 0 && s.p.y < ground {
                crossed = true
                s.crossed = true
                if (death ?? 0) <= 1 && (allowed || simd_distance(s.p,lastPoint) > 0.01) {
                    splash(s.p.x, ground)
                    lastPoint = s.p
                    lastHit = time
                }
            }
            samples[index] = s
        }
        flow += dt*5
        drawRibbon(camera)
        return crossed
    }

    private func splash(_ x: Double, _ ground: Double) {
        let node = SKSpriteNode(imageNamed: "splash1")
        node.anchorPoint.y = 0
        node.position = CGPoint(x: 400*x, y: 400*(ground-0.015))
        let scale = CGFloat.random(in: 28...40)/node.size.width
        node.setScale(scale/2)
        root.addChild(node)
        node.run(.sequence([.customAction(withDuration: 0.2) { node, t in
            let remaining = max(0, 1-t/0.2)
            node.setScale(scale*(1-0.5*remaining*remaining))
            node.alpha = min(1, remaining/0.4)
        }, .removeFromParent()]))
    }

    // PissEffect uses the previous segment's bottom edge as the next top edge.
    // Keep even zero-width edges so the mesh cannot span an inactive interval.
    private func drawRibbon(_ camera: Double) {
        typealias Point = SIMD2<Double>
        var edges: [(distance: Double, left: Point, right: Point)] = []
        edges.reserveCapacity(samples.count)
        var distance = 0.0
        let origin = Point(camera, 0)
        for i in 1..<samples.count {
            let b = samples[i], a = samples[i-1]
            let delta = b.p-a.p
            let d = simd_length(delta)
            let t = b.phase.truncatingRemainder(dividingBy: 1)
            let wave = t < 0.4 ? 1 : t < 0.5 ? 9-20*t : t < 0.9 ? -1 : 20*t-19
            let normal = d > 0 ? Point(-delta.y,delta.x) * (wave*b.width/(2*d)) : .zero
            if i == 1 { edges.append((0,a.p-origin+normal,a.p-origin-normal)) }
            distance += d
            edges.append((distance,b.p-origin+normal,b.p-origin-normal))
        }
        ribbon.isHidden = distance == 0 || !edges.contains { $0.left != $0.right }
        guard !ribbon.isHidden else { return }

        // Bound the undeformed sprite to the actual trail, including long falls.
        // Subtract camera in Double before narrowing the normalized grid to Float.
        var low = edges[0].left, high = low
        for edge in edges {
            low = simd_min(low, simd_min(edge.left, edge.right))
            high = simd_max(high, simd_max(edge.left, edge.right))
        }
        let extent = simd_max(high-low, Point(repeating: 0.0001))
        var uv: [SIMD2<Float>] = [], vertices: [SIMD2<Float>] = []
        uv.reserveCapacity(2*edges.count)
        vertices.reserveCapacity(2*edges.count)
        // SpriteKit stores bottom rows first. Java V grows from head to tail.
        for edge in edges.reversed() {
            let v = Float(1 - edge.distance/distance)
            uv.append(SIMD2(0,v))
            uv.append(SIMD2(1,v))
            vertices.append(SIMD2<Float>((edge.left-low)/extent))
            vertices.append(SIMD2<Float>((edge.right-low)/extent))
        }
        ribbon.position = CGPoint(x: 400*(camera+low.x), y: 400*low.y)
        ribbon.size = CGSize(width: 400*extent.x, height: 400*extent.y)
        offset.floatValue = Float(flow.truncatingRemainder(dividingBy: 1))
        length.floatValue = Float(distance*15)
        ribbon.warpGeometry = SKWarpGeometryGrid(columns: 1, rows: edges.count-1,
                                                 sourcePositions: uv, destinationPositions: vertices)
    }
}
