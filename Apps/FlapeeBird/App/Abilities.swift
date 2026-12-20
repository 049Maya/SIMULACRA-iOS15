import SpriteKit

// GBFlapeeBirdScreen.buildIngamePowerupButtons and buildDeathChanceMenu
final class AbilityControl {
    let plate: SKSpriteNode
    let cost = lettering("", 23)
    private let mask = SKSpriteNode(color: .white, size: .zero)
    private let border = sprite("jetstream-border", 400*758/1080)

    init(revive: Bool) {
        let w: CGFloat = 400 * (revive ? 535 : 700) / 1080
        plate = button(revive ? "multiplier-button" : "jetstream-button",
                       revive ? "REVIVE" : "JETSTREAM!", w, font: revive ? 33 : 32)
        plate.removeAllActions()
        for text in plate.children { text.position.x += w * 0.13 }
        let egg = sprite("egg", w * (revive ? 0.18 : 0.14))
        egg.position.x = w * (revive ? -0.29 : -0.34)
        egg.zRotation = .pi/18
        plate.addChild(egg)
        let outline = lettering("", 23)
        outline.name = "outline"
        cost.fontColor = .white
        cost.zPosition = 4
        cost.position.y = -2
        egg.addChild(cost)
        for x in [-1,0,1] {
            for y in [-1,0,1] where x != 0 || y != 0 {
                let stroke = outline.copy() as! SKLabelNode
                stroke.position = CGPoint(x: x, y: y-2)
                egg.addChild(stroke)
            }
        }
        let crop = SKCropNode()
        crop.zPosition = 6
        mask.anchorPoint = CGPoint(x: 1, y: 0.5)
        mask.position.x = w/2
        mask.size = plate.size
        crop.maskNode = mask
        crop.addChild(sprite(revive ? "revive-disabled-button" : "jetstream-disabled-button", w))
        plate.addChild(crop)
        border.color = .yellow
        border.colorBlendFactor = 1
        border.zPosition = -1
        border.isHidden = true
        plate.addChild(border)
    }

    func update(_ price: Int32, _ fraction: Double) {
        if cost.text != String(price) {
            cost.text = String(price)
            for case let label as SKLabelNode in cost.parent!.children { label.text = cost.text }
        }
        mask.xScale = max(0, min(1, fraction))
    }

    func ready() {
        border.run(.repeat(.sequence([.unhide(), .wait(forDuration: 0.15), .hide(),
                                      .wait(forDuration: 0.15)]), count: 4))
    }

    func attach(to parent: SKNode, at y: CGFloat, shake: Bool = false) {
        border.removeAllActions()
        border.isHidden = true
        plate.removeAllActions()
        plate.position = CGPoint(x: 0, y: y)
        plate.setScale(1)
        parent.addChild(plate)
        plate.zRotation = 0
        if !shake {
            plate.setScale(0)
            plate.zRotation = -.pi/2
            plate.run(.sequence([.wait(forDuration: 0.16),
                .group([.rotate(toAngle: 0, duration: 0.18), .scale(to: 1, duration: 0.18)]),
                abilityBounce(0.25, 0.08)]))
        } else {
            plate.run(.sequence([.scale(to: 1.15, duration: 0.12), .scale(to: 1, duration: 0.18)]))
        }
        if shake {
            plate.run(.repeatForever(.sequence([.wait(forDuration: 0.5), .customAction(withDuration: 0.5) { node, t in
                node.position.x = 20 * (1-2*t) * sin(12 * .pi * t)
            }])))
        }
    }
}

func abilityBounce(_ duration: Double, _ amplitude: CGFloat) -> SKAction {
    .customAction(withDuration: duration) { node, time in
        let progress = time / CGFloat(duration)
        let decay = (1-progress)*(1-progress)
        node.setScale(1 + sin(progress * 6 * .pi) * amplitude * decay)
    }
}
