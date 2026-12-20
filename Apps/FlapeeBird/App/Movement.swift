import SpriteKit

func sprite(_ name: String, _ width: CGFloat) -> SKSpriteNode {
    let node = SKSpriteNode(imageNamed: name)
    node.size = CGSize(width: width, height: width * node.size.height / node.size.width)
    return node
}

func lettering(_ text: String, _ points: CGFloat, regular: Bool = false) -> SKLabelNode {
    let label = SKLabelNode(fontNamed: regular ? "Gaegu-Regular" : "Gaegu-Bold")
    label.fontSize = points
    label.text = text
    label.fontColor = .black
    label.verticalAlignmentMode = .center
    label.zPosition = 2
    return label
}

func button(_ image: String, _ text: String, _ width: CGFloat, font: CGFloat? = nil) -> SKSpriteNode {
    let plate = sprite(image, width)
    for shadow in [true, false] {
        let label = lettering(text, font ?? width * 0.23)
        if shadow { label.position.x = 2 }
        else { label.fontColor = .white; label.position.y = 3; label.zPosition = 3 }
        plate.addChild(label)
    }
    plate.run(.repeatForever(.sequence([.scale(to: 1.04, duration: 0.75), .scale(to: 1, duration: 0.75)])))
    return plate
}

func windowPanel(_ pixels: Int) -> SKNode {
    let panel = SKNode()
    // PatchedSprite uses 32/96 UV borders but 21/373 destination borders.
    // Draw in double menu units so all slice boundaries fall on pixels.
    let source = UIImage(named: "window-bg")!.cgImage!
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let image = UIGraphicsImageRenderer(size: CGSize(width: 746, height: pixels), format: format).image { context in
        func patch(_ height: Int, _ color: UIColor, header: Bool) {
            let tinted = UIGraphicsImageRenderer(size: CGSize(width: 96, height: 96), format: format).image { tint in
                let original = UIImage(cgImage: source)
                original.draw(at: .zero)
                color.setFill()
                tint.fill(CGRect(x: 0, y: 0, width: 96, height: 96), blendMode: .multiply)
                original.draw(at: .zero, blendMode: .destinationIn, alpha: 1)
            }.cgImage!
            let xs = [0,42,704,746]
            let ys = [0,42,header ? height : height-42,height]
            for row in 0..<(header ? 2 : 3) {
                for col in 0..<3 {
                    let uv = CGRect(x: col*32, y: row*32, width: 32, height: 32)
                    let slice = UIImage(cgImage: tinted.cropping(to: uv)!)
                    slice.draw(in: CGRect(x: xs[col], y: ys[row], width: xs[col+1]-xs[col], height: ys[row+1]-ys[row]))
                }
            }
        }
        patch(pixels, UIColor(red: 1, green: 196/255, blue: 138/255, alpha: 1), header: false)
        patch(125, UIColor(red: 1, green: 117/255, blue: 25/255, alpha: 1), header: true)
        UIColor.black.setFill()
        context.fill(CGRect(x: 0, y: 123, width: 746, height: 5))
    }
    let face = SKSpriteNode(texture: SKTexture(image: image))
    face.setScale(400.0/1024)
    panel.addChild(face)
    return panel
}

private func scorePanel(_ score: Int) -> SKNode {
    let panel = windowPanel(380)
    let title = lettering("YOUR SCORE", 26)
    title.position.y = 49
    panel.addChild(title)
    let number = lettering(String(score), 62, regular: true)
    number.position.y = -24
    panel.addChild(number)
    return panel
}

private func basicGroup(_ score: Int, play: SKSpriteNode) -> SKNode {
    let panel = scorePanel(score)
    play.position = CGPoint(x: 0, y: -220)
    panel.addChild(play)
    enter(panel)
    return panel
}

func enter(_ panel: SKNode) {
    panel.zRotation = .pi/2
    panel.setScale(0)
    let entrance = SKAction.group([.rotate(toAngle: 0, duration: 0.18), .scale(to: 1, duration: 0.18)])
    entrance.timingMode = .easeIn
    let settle = SKAction.customAction(withDuration: 0.25) { node, t in
        let u = min(1, t/0.25)
        node.setScale(1 + 0.08*(1-u)*(1-u)*sin(6 * .pi*u))
    }
    panel.run(.sequence([.wait(forDuration: 0.16), entrance, settle]))
}

final class Movement: SKScene {
    private var course = courseStart(arc4random())
    private(set) var menu = true
    private let world = SKNode()
    private let daylight = Daylight()
    private let sky = sprite("background", 400)
    private let soil = SKSpriteNode(color: UIColor(red: 238/255, green: 223/255, blue: 142/255, alpha: 1),
                                    size: CGSize(width: 400, height: 500))
    private let scenery = Scenery()
    private let stream = BirdStream()
    private let flash = SKSpriteNode(color: .white, size: .zero)
    private var idleDistance = 0.0, deathVelocity = 1.4
    private var preview = motionStart(-0.6, 8.0/9)
    private var previousEffectTime = 0.0, nextPreviewFlap = 0.0
    private let pipeTextures = (1...4).map { SKTexture(imageNamed: "pipe_\($0)") }
    private let gates = (0..<(2 * Int(GateCount))).map { sprite("pipe_\($0 % 4 + 1)", 120) }
    private let bird = sprite("bird", 60)
    private let safeFrame = SKNode()
    private let overlay = SKNode()
    private let play = button("play-button", "PLAY!", 170)
    #if DEBUG
    private let hud = SKLabelNode(fontNamed: "Menlo-Bold")
    #endif
    private var points = SKLabelNode()
    private var shown = -1
    private var last: Double?
    private var frameTime: Double?
    private var clock = 0.0, elapsed = 0.0, interval = 0.0
    private var frames = 0
    private var height: CGFloat = 712
    private let audio = GameAudio()
    private weak var playTouch: UITouch?
    private var lastCrossing = -1.0
    private var streamVolume: Float = 0
    private var nextFlapSound = 0.0
    private var bestScore = BestScore()
    private var advanced = false
    private var resultShown = false
    private var transitioning = false
    private var reward: RewardPanel?
    private weak var abilityTouch: UITouch?
    private var pressedPlate: SKSpriteNode?
    private var restingY: CGFloat = 0
    private let jet = AbilityControl(revive: false)
    private let revive = AbilityControl(revive: true)
    private let die = button("back-button", "DIE", 130)
    private let eggs = eggCounter()

    private func returnToMenu() {
        menu = true
        advanced = bestScore.royale
        idleDistance = 0
        course = advanced ? royaleStart(arc4random(), Int32(bestScore.value), bestScore.celebrated ? 1 : 0) : courseStart(arc4random())
        scenery.clear()
        stream.clear()
        presentPhase()
    }

    private func exitPanels(keepTitle: Bool = false, _ completion: @escaping () -> Void) {
        transitioning = true
        for node in overlay.children where !keepTitle || node.name != "banner" { disappear(node) }
        overlay.run(.sequence([.wait(forDuration: 0.28), .run { [weak self] in
            self?.transitioning = false
            completion()
        }]))
    }

    private func displayMenu(scores: Bool = false, gameOver: Bool = false) {
        play.removeFromParent()
        reward = nil
        if advanced && bestScore.pending > 0 {
            let panel = RewardPanel()
            overlay.addChild(panel)
            reward = panel
            panel.run(.sequence([.wait(forDuration: 0.05), .run { [weak self] in self?.audio.effect("lootbox") }]))
        } else if advanced {
            royaleMenu(overlay, play, bestScore, scores: scores, gameOver: gameOver)
        } else {
            if !gameOver {
                let title = sprite("flapee-title", 368)
                title.position.y = 248
                overlay.addChild(title)
                title.run(.repeatForever(.sequence([.moveBy(x: 0, y: 2.4, duration: 0.5),
                                                   .moveBy(x: 0, y: -2.4, duration: 0.5)])))
            }
            let group = basicGroup(bestScore.value, play: play)
            group.position.y = -20
            overlay.addChild(group)
            modeButton(overlay, bestScore.unlocked ? "ROYALE" : "UNLOCK ROYALE", 108)
        }
    }

    private func finishReward() {
        guard !transitioning else { return }
        exitPanels { [weak self] in self?.returnToMenu() }
    }
    #if DEBUG
    var telemetry = false { didSet { hud.isHidden = !telemetry } }
    #endif
    var running = false {
        didSet { if !running { cancelPress() }; audio.running(running); frameTime = nil; last = nil; interval = 0; frames = 0 }
    }

    override func didMove(to view: SKView) {
        guard world.parent == nil else { return }
        addChild(world)
        sky.position.x = 200
        world.addChild(sky)
        world.addChild(daylight.sun)
        world.addChild(daylight.foreground)
        soil.position.x = 200
        soil.zPosition = 5
        world.addChild(soil)
        daylight.foreground.addChild(stream.root)
        flash.zPosition = 20
        flash.alpha = 0
        world.addChild(flash)
        for gate in gates {
            gate.anchorPoint.y = 1
            gate.zPosition = 4.5
            daylight.foreground.addChild(gate)
        }
        bird.zPosition = 7
        daylight.foreground.addChild(bird)
        overlay.zPosition = 8
        world.addChild(safeFrame)
        safeFrame.addChild(overlay)
        safeFrame.addChild(eggs)
        advanced = bestScore.royale
        if advanced { course = royaleStart(arc4random(), Int32(bestScore.value), bestScore.celebrated ? 1 : 0) }
        #if DEBUG
        hud.numberOfLines = 2
        hud.fontSize = 12
        hud.isHidden = !telemetry
        hud.zPosition = 10
        world.addChild(hud)
        #endif
        presentPhase()
    }

    func layout(_ bounds: CGSize, _ safe: UIEdgeInsets) {
        size = bounds
        let scale = bounds.width / 400
        world.setScale(scale)
        height = bounds.height / scale
        let inset = max(safe.top, safe.bottom) / scale
        safeFrame.position = CGPoint(x: 200, y: height/2)
        sky.position.y = height/2
        flash.position = sky.position
        flash.size = CGSize(width: 400, height: height)
        #if DEBUG
        hud.position = CGPoint(x: 200, y: height/2-280)
        #endif
        safeFrame.setScale(min(1, (height/2 - inset)/300))
        eggs.position = CGPoint(x: 147, y: (height/2-inset)/safeFrame.xScale-20)
        render()
    }

    private var prompt: SKSpriteNode?
    private var tutorialPhase = 0.0

    // StaticSprite runs its idle loop alongside the entrance and retains
    // loop progress across attachments. Toast starts on the first flap.
    private func updatePrompt() {
        guard let prompt else { return }
        if course.phase == CourseReady {
            let entrance = min(1, max(0, elapsed - 0.3))
            let phase = (tutorialPhase + elapsed).truncatingRemainder(dividingBy: 0.5)
            prompt.alpha = entrance * (phase <= 0.25 ? 1 : 0.5)
        } else if elapsed >= 3.47 {
            prompt.removeFromParent()
            self.prompt = nil
        } else {
            // ScaleAnim collapses the title, NullAnim restores full size.
            let visible = (1.0..<1.12).contains(elapsed)
                || (1.24..<1.36).contains(elapsed)
                || (1.48..<1.60).contains(elapsed)
                || elapsed >= 1.72
            prompt.setScale(visible ? 1 : 0)
            prompt.alpha = min(1, (3.47 - elapsed) / 0.25)
        }
    }

    private func presentPhase() {
        cancelPress()
        prompt = nil
        elapsed = 0
        overlay.removeAllActions()
        overlay.removeAllChildren()
        overlay.alpha = 1
        overlay.setScale(1)
        func place(_ node: SKNode, _ x: CGFloat, _ y: CGFloat) {
            node.position = CGPoint(x: x, y: y)
            overlay.addChild(node)
        }
        eggs.isHidden = !advanced
        resultShown = false
        if menu {
            displayMenu()
        } else if course.phase == CourseReady {
            if course.recharge < 0 {
                jet.attach(to: overlay, at: -eggs.position.y + 26)
                jet.plate.removeAllActions()
                jet.plate.zRotation = 0
                jet.plate.setScale(1)
            }
            let hint = sprite("flap-tutorial", 400 * 132 / 288)
            prompt = hint
            place(hint, 0, -168)
        } else if course.phase == CourseChance {
            if course.score > 0 { overlay.addChild(points) }
            revive.attach(to: overlay, at: -36, shake: true)
            place(die, 0, -112)
            die.setScale(0)
            die.run(.sequence([.wait(forDuration: 0.3), .scale(to: 1, duration: 0.3)]))
        } else if course.phase == CourseOver {
            if course.score > 0 { overlay.addChild(points) }
            if course.won != 0 { showResult(); return }
            let title = sprite("game-over-title", 321)
            title.name = "banner"
            place(title, 0, 248)
            title.setScale(0)
            title.run(.scale(to: 1, duration: 0.2))
        } else {
            if advanced { jet.attach(to: overlay, at: -eggs.position.y + 26) }
            let title = sprite("get-ready-title", 400 * 245 / 288)
            prompt = title
            place(title, 0, 220)
            shown = -1
        }
    }

    private func showResult() {
        resultShown = true
        audio.music("theme")
        if advanced && (course.won != 0 || (course.celebrated == 0 && course.score > course.priorBest)) {
            overlay.removeAllChildren()
            audio.effect("new-high-score")
            let won = course.won != 0
            celebrate(overlay, won, bestScore.board.firstIndex { $0.name == "You" }! + 1)
            overlay.run(.sequence([.wait(forDuration: won ? 8 : 4), .run { [weak self] in
                self?.exitPanels { [weak self] in self?.returnToMenu() }
            }]))
        } else {
            displayMenu(gameOver: true)
        }
    }

    func reset() {
        play.removeFromParent()
        scenery.clear()
        stream.clear()
        audio.music("theme-muted")
        nextFlapSound = clock
        lastCrossing = -1
        idleDistance = 0
        let seed = course.phase == CourseOver ? course.seed : arc4random()
        course = bestScore.royale ? royaleStart(seed, Int32(bestScore.value), bestScore.celebrated ? 1 : 0) : courseStart(seed)
        last = nil
        menu = false
        presentPhase()
        render()
    }

    private func settleRoyale() {
        bestScore.settle(course.score, prior: course.priorBest)
        presentPhase()
        if course.won == 0 {
            elapsed = 2
            showResult()
        }
    }

    private func advance(_ now: Double) {
        defer { last = now }
        guard let last, course.phase == CoursePlaying || course.phase == CourseChance || (course.phase == CourseReady && course.recharge > 0) else { return }
        let before = course
        courseAdvance(&course, now-last)
        if course.score > before.score {
            if !advanced { bestScore.record(course.score) }
            audio.effect("point")
        }
        if before.motion.state.flaps != course.motion.state.flaps { stream.flap(); flapSound() }
        if before.recharge > 0 && course.recharge == 0 && course.phase == CoursePlaying { jet.ready() }
        guard course.phase != before.phase else { return }
        if course.phase == CourseReady {
            audio.music("theme-muted")
            presentPhase()
            return
        }
        if before.phase == CoursePlaying && course.won == 0 {
            let state = course.motion.state
            let velocity = before.motion.state.velocity
            deathVelocity = velocity > 0 ? -velocity : 1.4
            audio.music(advanced ? "heartbeat" : nil)
            audio.effect(state.y <= state.floorY ? "hit-ground" : "hit-pipe", variants: 2)
        }
        if advanced && course.phase == CourseOver { settleRoyale() }
        else { presentPhase() }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard running, let touch = touches.first else { return }
        if menu || course.phase == CourseOver {
            guard !transitioning else { return }
            if let reward {
                if reward.opened { finishReward() }
                else if reward.ready {
                    let amount = bestScore.claimReward()
                    guard amount > 0 else { return }
                    audio.effect("lootbox-open")
                    reward.open(amount)
                    reward.run(.sequence([.wait(forDuration: 3), .run { [weak self] in self?.finishReward() }]))
                }
                return
            }
            for name in ["mode", "scores", "back"] {
                guard let control = overlay.childNode(withName: "//" + name),
                      let parent = control.parent, parent.xScale > 0,
                      control.contains(touch.location(in: parent)) else { continue }
                playTouch = touch
                audio.effect("button-pressed")
                exitPanels(keepTitle: name != "mode") { [weak self] in
                    guard let self else { return }
                    if name == "mode" {
                        self.bestScore.selectRoyale(!self.advanced)
                        self.returnToMenu()
                    } else {
                        for node in self.overlay.children where node.name != "banner" { node.removeFromParent() }
                        self.displayMenu(scores: name == "scores", gameOver: !self.menu)
                    }
                }
                return
            }
            if let group = play.parent, group.xScale > 0, play.contains(touch.location(in: group)) {
                playTouch = touch
                audio.effect("button-pressed")
                if advanced {
                    if let copy = play.copy() as? SKSpriteNode { play.parent?.addChild(copy) }
                    for node in overlay.children {
                        node.removeFromParent()
                        safeFrame.addChild(node)
                        node.zPosition += 8
                        disappear(node)
                    }
                }
                reset()
            }
            return
        }
        let wasPlaying = course.phase == CoursePlaying
        advance(CACurrentMediaTime())
        guard course.phase != CourseOver, course.ability == Manual,
              !wasPlaying || course.phase == CoursePlaying else { render(); return }
        let location = touch.location(in: overlay)
        guard pressedPlate == nil else { return }
        if course.phase == CourseChance {
            if revive.plate.contains(location) { press(revive.plate, touch) }
            else if die.xScale > 0 && die.contains(location) { press(die, touch) }
            return
        }
        if advanced && wasPlaying && jet.plate.contains(location) {
            if course.recharge == 0 { press(jet.plate, touch) }
            return
        }
        stream.flap()
        flapSound()
        courseTap(&course)
        if !wasPlaying {
            tutorialPhase = (tutorialPhase + elapsed).truncatingRemainder(dividingBy: 0.5)
            presentPhase()
        }
        render()
    }

    private func press(_ plate: SKSpriteNode, _ touch: UITouch) {
        abilityTouch = touch
        pressedPlate = plate
        if plate.action(forKey: "press") == nil { restingY = plate.position.y } else { plate.position.y = restingY }
        audio.effect("button-pressed")
        plate.position.y -= 0.03 * plate.size.width
        let shrink = SKAction.scale(to: 0.95, duration: 0.15)
        shrink.timingMode = .easeOut
        plate.run(shrink, withKey: "press")
    }

    private func cancelPress() {
        pressedPlate?.removeAction(forKey: "press")
        pressedPlate?.position.y = restingY
        pressedPlate?.setScale(1)
        pressedPlate = nil
        abilityTouch = nil
    }

    private func release(_ touch: UITouch) {
        advance(CACurrentMediaTime())
        guard let plate = pressedPlate else { return }
        let inside = plate.contains(touch.location(in: overlay))
        let y = plate.position.y
        cancelPress()
        plate.position.y = y
        let lift = SKAction.moveTo(y: restingY, duration: 0.3)
        lift.timingMode = .easeOut
        plate.run(.group([lift, abilityBounce(0.3, 0.05)]), withKey: "press")
        audio.effect("button-released")
        guard inside else { return }
        if plate === jet.plate && courseBoost(&course) != 0 {
            audio.music("theme-fast")
        } else if plate === revive.plate && courseRevive(&course) != 0 {
            stream.clear(reviving: true)
            streamVolume = 0
            lastCrossing = -1
            audio.stream(0)
            audio.music("theme-muted")
            audio.effect("revive")
            overlay.removeAllChildren()
            shown = -1
            elapsed = 0
        } else if plate === die && course.phase == CourseChance {
            courseDie(&course)
            settleRoyale()
        }
        render()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let abilityTouch, touches.contains(abilityTouch) { release(abilityTouch) }
        if let playTouch, touches.contains(playTouch) {
            self.playTouch = nil
            audio.effect("button-released")
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.playTouch = nil
        cancelPress()
    }

    private func flapSound() {
        guard clock >= nextFlapSound else { return }
        nextFlapSound = clock + 0.15
        audio.effect("flap", variants: 3)
    }

    override func update(_ currentTime: TimeInterval) {
        guard running else { return }
        let now = CACurrentMediaTime()
        if let frameTime {
            let dt = now-frameTime
            let step = min(dt, 0.1)
            if (menu && !advanced) || (!menu && course.phase == CourseReady) { idleDistance += step*0.4 }
            if advanced && (menu || course.won != 0) {
                let previous = course.motion.state.flaps
                courseAutopilot(&course, step)
                if course.motion.state.flaps != previous { stream.flap(); flapSound() }
            } else if menu {
                motionAdvance(&preview, step)
                let target = previewTarget()
                if preview.state.y < target && clock >= nextPreviewFlap {
                    nextPreviewFlap = clock + 0.15
                    motionFlap(&preview)
                    stream.flap()
                    flapSound()
                }
            }
            clock += step * (course.ability == Manual ? 1 : 2)
            elapsed += min(dt, 0.1)
            interval += dt
            frames += 1
        }
        frameTime = now
        advance(now)
        if interval >= 0.5 {
            #if DEBUG
            if telemetry {
                let s = course.motion.state
                hud.text = String(format: "X %+.2f Y %+.3f V %+.3f  %llu taps\n%.2f s   %d Hz   %.1f FPS",
                                  s.x, s.y, s.velocity, s.flaps, Double(s.ticks)/Double(MotionHz),
                                  MotionHz, Double(frames)/interval)
            }
            #endif
            interval = 0
            frames = 0
        }
        render()
    }

    // Menu-only attract loop. Read the C gates without advancing the playable course.
    private let previewCenters = [0.06, Double.random(in: -0.23...0.35)]
    private func previewX(_ index: Int) -> Double {
        let span = 0.9*2
        let start = 0.5 + 0.9*Double(index) - idleDistance
        return start + max(0, ceil((-0.65-start)/span))*span
    }

    private func previewTarget() -> Double {
        let indices = (0..<2).filter { previewX($0) > -0.465 }
        guard let i = indices.min(by: { previewX($0) < previewX($1) }) else { return 0 }
        return previewCenters[i] + 0.075/2 - 1.0/12
    }

    // Design coordinates are 400 points per world unit, including on tall phones.
    private func render() {
        updatePrompt()
        let basicPreview = menu && !advanced
        let s = basicPreview ? preview.state : course.motion.state
        let floorY = height/2 + s.floorY*400
        let camera = idleDistance + Double(course.motion.state.ticks)*0.4/Double(MotionHz)
        soil.position.y = floorY - 410
        daylight.update(time: clock, floor: floorY, height: height)
        scenery.render(in: daylight.foreground, groundParent: world, camera: camera, time: clock, floor: floorY)
        for (i, gate) in gates.enumerated() {
            let g = courseGate(&course, Int32(i/2))
            let lower = i.isMultiple(of: 2)
            gate.isHidden = basicPreview ? i >= 4 : g.gap == 0
            if gate.isHidden { continue }
            let center = basicPreview ? previewCenters[i/2] : g.center
            let gap = basicPreview ? 0.45 : g.gap
            let texture = pipeTextures[basicPreview ? i % 4 : Int(lower ? g.bottom : g.top)]
            if gate.texture !== texture { gate.texture = texture }
            let lip = height/2 + 400*(center + (lower ? -1 : 1)*gap/2)
            gate.yScale = lower ? 1 : -1
            let x = basicPreview ? previewX(Int(i/2)) : g.x
            gate.position = CGPoint(x: 200+400*x, y: lip)
        }

        let idle = !menu && course.phase == CourseReady
        let finished = !menu && course.phase == CourseOver
        let chance = course.phase == CourseChance
        let dead = chance || (finished && course.won == 0)
        let boost = course.ability == Boost || course.ability == Clearance
        let age = Double(course.age)/60
        bird.setScale(boost ? 1.2 + 0.2*sin(2 * .pi * age/0.3) : 1)
        bird.color = .white
        bird.colorBlendFactor = course.ability == Recovery && course.age % 12 >= 6 ? 0.65 : 0
        if chance {
            revive.update(actionPrice(&course, Int32(Revival)), Double(course.chance)/300)
        } else if advanced && jet.plate.parent != nil {
            jet.update(actionPrice(&course, Int32(Jetstream)), course.recharge == 0 ? 0 :
                1 - Double(max(0, course.recharge-1))/600)
        }
        let remaining = max(0, 1-elapsed/0.4)
        flash.alpha = dead ? remaining*remaining : 0
        if finished && elapsed >= 2 && !resultShown { showResult() }
        bird.position = CGPoint(x: 200+s.x*400, y: height/2+s.y*400)
        bird.zRotation = (15 + min(0, s.velocity + 0.4)*50) * .pi / 180
        if idle {
            bird.position.y += sin(clock*2 * .pi)*3.6
        } else if dead {
            let t = min(2, elapsed)
            if !advanced { bird.position.y = max(floorY, bird.position.y+400*deathVelocity*t-600*t*t) }
            // QuadraticGraph(0, -180, 2, true) takes b=2 and defaults to one second.
            let u = max(0, 1-t)
            bird.zRotation = (180 - 178*u*u - 2*u) * .pi / 180
        } else if !menu && !finished && course.score > 0 && shown != Int(course.score) {
            shown = Int(course.score)
            points.removeFromParent()
            points = lettering(String(shown), 210)
            points.fontColor = .white
            points.alpha = 0.2
            points.zPosition = -7.5
            points.position.y = 60
            overlay.addChild(points)
            points.setScale(1.24)
            points.run(.scale(to: 1, duration: 0.14))
        }
        stream.root.position = CGPoint(x: bird.position.x-camera*400, y: height/2)
        if clock > previousEffectTime {
            let y = dead ? (bird.position.y-height/2)/400 : s.y
            let crossed = stream.update(time: clock, dt: clock-previousEffectTime, camera: camera, y: y,
                          rotation: bird.zRotation, death: dead ? elapsed : nil, ground: s.floorY, boost: boost, force: course.ability == Boost)
            if crossed && !dead { lastCrossing = clock }
            let volume = Float(max(0, 1 - (clock - lastCrossing) / 0.1))
            if volume != streamVolume {
                audio.stream(volume)
                streamVolume = volume
            }
            previousEffectTime = clock
        }
    }
}
