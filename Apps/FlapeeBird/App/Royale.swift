import SpriteKit

private extension SKNode {
    func put(_ child: SKNode, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat = 1) {
        child.position = CGPoint(x: x, y: y)
        child.zPosition = z
        addChild(child)
    }
}

private func outlined(_ text: String, _ size: CGFloat, color: UIColor = .white) -> SKLabelNode {
    let node = lettering(text, size)
    let shadow = NSShadow()
    shadow.shadowColor = UIColor.black
    shadow.shadowOffset = CGSize(width: 2, height: 3)
    node.attributedText = NSAttributedString(string: text, attributes: [
        .font: UIFont(name: "Gaegu-Bold", size: size) ?? UIFont.boldSystemFont(ofSize: size),
        .foregroundColor: color, .strokeColor: UIColor.black, .strokeWidth: -4, .shadow: shadow
    ])
    return node
}

func disappear(_ node: SKNode) {
    node.removeAllActions()
    let shrink = SKAction.group([.rotate(byAngle: -.pi/2, duration: 0.18), .scale(to: 0, duration: 0.18)])
    shrink.timingMode = .easeIn
    node.run(.sequence([.scale(to: 1.1, duration: 0.1), shrink, .removeFromParent()]))
}

func eggCounter() -> SKNode {
    let counter = SKNode()
    counter.zPosition = 16
    // Gaegu lacks U+221E. Turn its handwritten eight sideways and keep
    // the former 37-point infinity's ink bounds centered on the same anchor.
    let font = CTFontCreateWithName("Gaegu-Bold" as CFString, 37, nil)
    var character: UniChar = 0x38
    var glyph: CGGlyph = 0
    CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
    let path = CTFontCreatePathForGlyph(font, glyph, nil)!
    let bounds = path.boundingBoxOfPath
    let format = UIGraphicsImageRendererFormat()
    format.scale = 4
    let canvas = CGSize(width: 32, height: 22)
    let image = UIGraphicsImageRenderer(size: canvas, format: format).image { renderer in
        let context = renderer.cgContext
        context.translateBy(x: canvas.width/2, y: canvas.height/2)
        context.rotate(by: .pi/2)
        context.scaleBy(x: 14.706/bounds.width, y: -25.148/bounds.height)
        context.translateBy(x: -bounds.midX, y: -bounds.midY)
        context.setLineJoin(.round)
        // GBFlapeeBirdScreen.eggsFont uses a 3 px outside border at 48 px.
        context.setLineWidth(2 * 37 * 3 / 48)
        context.setStrokeColor(UIColor.black.cgColor)
        context.setFillColor(UIColor.yellow.cgColor)
        context.addPath(path)
        context.strokePath()
        context.addPath(path)
        context.fillPath()
    }
    let infinity = SKSpriteNode(texture: SKTexture(image: image), size: canvas)
    counter.put(infinity, -12, 0)
    counter.put(sprite("egg", 24), 19, 0)
    return counter
}

func modeButton(_ parent: SKNode, _ text: String, _ y: CGFloat) {
    let control = button("highscore-button", text, 150, font: 18)
    control.name = "mode"
    let holder = SKNode()
    holder.addChild(control)
    parent.put(holder, 0, y)
    enter(holder)
}

private func bounce(_ duration: Double, _ amplitude: CGFloat = 0.1) -> SKAction {
    .customAction(withDuration: duration) { node, t in
        let u = t / CGFloat(duration)
        node.setScale(1 + amplitude*(1-u)*(1-u)*sin(6 * .pi*u))
    }
}

// Additive copies preserve the title's alpha silhouette as the 3x flash falls away.
private func brighten(_ node: SKSpriteNode, duration: Double) {
    for _ in 0..<2 {
        let light = SKSpriteNode(texture: node.texture, size: node.size)
        light.blendMode = .add
        let fade = SKAction.fadeOut(withDuration: duration)
        fade.timingMode = .easeOut
        node.addChild(light)
        light.run(.sequence([fade, .removeFromParent()]))
    }
}

func royaleMenu(_ parent: SKNode, _ play: SKSpriteNode, _ profile: BestScore,
                scores: Bool, gameOver: Bool) {
    let panel = windowPanel(scores ? 1100 : 400)
    parent.put(panel, 0, scores ? -28 : 70)
    enter(panel)
    let top: CGFloat = scores ? 215 : 78
    panel.put(lettering(scores ? "HIGH SCORES" : "YOUR FRIENDS", 26), 0, top-24)
    let rows = profile.board.filter { scores || $0.name == "You" || $0.name == "Teddy" }
    let pitch: CGFloat = scores ? 44 : 43
    for (i, row) in rows.enumerated() {
        let y = top - 50 - (CGFloat(i)+0.5)*pitch
        let player = row.name == "You"
        if player {
            panel.put(SKSpriteNode(color: UIColor(red: 1, green: 152/255, blue: 39/255, alpha: 1),
                                  size: CGSize(width: 285, height: pitch)), 0, y)
        }
        let name = lettering(row.name, 25, regular: !player)
        name.horizontalAlignmentMode = .left
        let score = lettering(String(row.score), 25, regular: !player)
        score.horizontalAlignmentMode = .right
        panel.put(name, -123, y, 2)
        panel.put(score, 123, y, 2)
    }
    if scores {
        let back = button("back-button", "BACK", 129)
        back.name = "back"
        panel.put(back, 0, -217, 3)
        return
    }
    if !gameOver && parent.childNode(withName: "banner") == nil {
        let title = sprite("flapee-royale-title", 368)
        title.name = "banner"
        parent.put(title, 0, 224)
        brighten(title, duration: 1)
        title.run(.repeatForever(.customAction(withDuration: 1) { node, t in
            node.position.y = 224 + 1.2*sin(2 * .pi*t)
        }))
    }
    let high = button("highscore-button", "HIGH SCORES", 197, font: 26)
    high.name = "scores"
    panel.put(high, 0, -94, 3)
    let holder = SKNode()
    holder.addChild(play)
    play.position = .zero
    parent.put(holder, 0, -153)
    enter(holder)
    modeButton(parent, "ORDINARY", -251)
}

func celebrate(_ parent: SKNode, _ won: Bool, _ rank: Int) {
    let splat = sprite("highscore-splat", 380)
    parent.put(splat, 0, -132)
    splat.put(outlined("NEW", 43, color: .yellow), 0, 26)
    splat.put(outlined("HIGHSCORE!", 42, color: .yellow), 0, -17)
    brighten(splat, duration: 0.12)
    splat.setScale(0.5)
    splat.run(.sequence([.scale(to: 1, duration: 0.12), bounce(0.3),
                         .repeatForever(.sequence([.scale(to: 1.025, duration: 0.1), .scale(to: 1, duration: 0.1)]))]))
    if won {
        let holder = SKNode()
        parent.put(holder, 0, 208)
        enter(holder)
        let winner = sprite("winner-royale", 340)
        winner.zRotation = .pi/18
        holder.put(winner, 0, 0)
        let caption = outlined("ROYALE FLUSH!", 29)
        caption.zRotation = -.pi/90
        winner.put(caption, 51, -2)
        winner.run(.repeatForever(.sequence([bounce(0.4), .wait(forDuration: 0.5)])))
        let rays = sprite("celebration-rays", 476)
        holder.put(rays, 0, 0, -1)
        rays.color = UIColor(red: 1, green: 1, blue: 193/255, alpha: 1)
        rays.colorBlendFactor = 1
        rays.alpha = 0
        rays.run(.fadeAlpha(to: 0.6, duration: 1))
        rays.run(.customAction(withDuration: 16.5) { node, t in
            node.zRotation = -2 * .pi*t/10
            node.setScale(1.2 + 0.2*sin(.pi*t))
        })
    } else {
        let label = outlined("YOU PLACED #\(rank)", 38)
        parent.put(label, 0, 248)
        label.setScale(1.1)
        label.run(.sequence([.wait(forDuration: 0.2), .scale(to: 1, duration: 0.12)]))
    }
}

final class RewardPanel: SKNode {
    private let chest = sprite("chest-closed", 242)
    private let hint = lettering("Tap to Open", 29)
    private(set) var opened = false
    private(set) var ready = false

    override init() {
        super.init()
        position.y = -48
        let panel = windowPanel(760)
        panel.setScale(1.187)
        put(panel, 0, 0)
        put(lettering("YOUR REWARD", 30), 0, 147, 2)
        let pool = sprite("chest-pee", 242)
        put(pool, -3, -76, 2)
        pool.setScale(0)
        pool.run(.sequence([.wait(forDuration: 1.1), .scale(to: 0.5, duration: 0),
                            .scale(to: 1, duration: 5.3)]))
        put(chest, 21, 405, 3)
        chest.isHidden = true
        chest.run(.sequence([.wait(forDuration: 0.5), .unhide(), .moveTo(y: -7, duration: 0.25),
                             bounce(0.3), .repeatForever(.sequence([.wait(forDuration: 1),
                             .run { [weak self] in
                                if let self { brighten(self.chest, duration: 0.1) }
                             }, .wait(forDuration: 0.2), .run { [weak self] in
                                if let self { brighten(self.chest, duration: 0.1) }
                             }]))]))
        put(hint, 0, -136, 4)
        hint.isHidden = true
        hint.run(.sequence([.wait(forDuration: 0.7), .unhide(), .repeatForever(.sequence([
            .run { [weak self] in self?.hint.fontColor = .yellow }, .wait(forDuration: 0.15),
            .run { [weak self] in self?.hint.fontColor = .black }, .wait(forDuration: 0.15)
        ]))]))
        enter(self)
        run(.sequence([.wait(forDuration: 1), .run { [weak self] in self?.ready = true }]))
    }

    required init?(coder: NSCoder) { nil }

    func open(_ amount: Int) {
        opened = true
        hint.removeFromParent()
        chest.removeAllActions()
        chest.removeAllChildren()
        chest.texture = SKTexture(imageNamed: "chest-open")
        chest.run(bounce(0.5, 0.2))
        let prize = outlined("+\(amount)", 56)
        prize.setScale(min(1, 245/max(1, prize.frame.width)))
        let group = SKNode()
        group.put(prize, -22, 0)
        group.put(sprite("egg", 36), prize.frame.width/2+5, 0)
        put(group, 0, 20, 5)
        group.alpha = 0
        group.run(.group([.fadeIn(withDuration: 0.5), .moveTo(y: 225, duration: 0.5)]))
    }
}
