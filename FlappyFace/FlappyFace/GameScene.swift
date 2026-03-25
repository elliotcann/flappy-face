import SpriteKit
import UIKit

// MARK: - Physics categories
private struct Physics {
    static let bird:   UInt32 = 0x1 << 0
    static let pipe:   UInt32 = 0x1 << 1
    static let ground: UInt32 = 0x1 << 2
    static let score:  UInt32 = 0x1 << 3
}

// MARK: - GameScene
class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: Nodes
    private var bird: SKNode!
    private var birdSprite: SKSpriteNode!
    private var ground1: SKSpriteNode!
    private var ground2: SKSpriteNode!
    private var background: SKSpriteNode!
    private var scoreLabel: SKLabelNode!
    private var getReadyNode: SKNode!
    private var gameOverNode: SKNode?

    // MARK: State
    private enum State { case ready, playing, dead }
    private var state: State = .ready
    private var score = 0

    // MARK: Constants (matching original proportions)
    private let gravity:       CGFloat = -9.8 * 55
    private let flapImpulse:   CGFloat = 280
    private let pipeSpeed:     CGFloat = -120
    private let pipeInterval:  TimeInterval = 2.2
    private let pipeGap:       CGFloat = 145
    private let groundHeight:  CGFloat = 112
    private let birdSize:      CGFloat = 54

    weak var gameDelegate: GameSceneDelegate?

    // MARK: Setup
    override func didMove(to view: SKView) {
        physicsWorld.gravity = CGVector(dx: 0, dy: gravity)
        physicsWorld.contactDelegate = self
        setupBackground()
        setupGround()
        setupBird()
        setupScoreLabel()
        setupGetReady()
    }

    private func setupBackground() {
        let bg = SKSpriteNode(color: UIColor(red: 0.49, green: 0.78, blue: 0.97, alpha: 1), size: size)
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bg.zPosition = -10
        addChild(bg)

        // Sun
        let sun = SKShapeNode(circleOfRadius: 28)
        sun.fillColor = UIColor(red: 1.0, green: 0.93, blue: 0.4, alpha: 1)
        sun.strokeColor = .clear
        sun.position = CGPoint(x: size.width * 0.75, y: size.height * 0.78)
        sun.zPosition = -8
        addChild(sun)

        // Clouds (static)
        for _ in 0..<3 {
            let cloud = makeCloud()
            cloud.position = CGPoint(x: CGFloat.random(in: 50...(size.width - 50)),
                                     y: CGFloat.random(in: size.height * 0.55...size.height * 0.85))
            cloud.zPosition = -7
            addChild(cloud)
        }
    }

    private func makeCloud() -> SKNode {
        let node = SKNode()
        let positions: [(CGFloat, CGFloat, CGFloat)] = [(0,0,22),(20,8,18),(-20,8,18)]
        for (dx, dy, r) in positions {
            let c = SKShapeNode(circleOfRadius: r)
            c.fillColor = .white
            c.strokeColor = .clear
            c.position = CGPoint(x: dx, y: dy)
            node.addChild(c)
        }
        return node
    }

    private func setupGround() {
        let gColor = UIColor(red: 0.87, green: 0.72, blue: 0.44, alpha: 1)
        let gHeight: CGFloat = groundHeight

        ground1 = SKSpriteNode(color: gColor, size: CGSize(width: size.width, height: gHeight))
        ground1.position = CGPoint(x: size.width / 2, y: gHeight / 2)
        ground1.zPosition = 5
        addChild(ground1)

        ground2 = SKSpriteNode(color: gColor, size: CGSize(width: size.width, height: gHeight))
        ground2.position = CGPoint(x: size.width * 1.5, y: gHeight / 2)
        ground2.zPosition = 5
        addChild(ground2)

        // Green grass strip
        for g in [ground1!, ground2!] {
            let grass = SKSpriteNode(color: UIColor(red: 0.37, green: 0.75, blue: 0.29, alpha: 1),
                                     size: CGSize(width: g.size.width, height: 18))
            grass.position = CGPoint(x: 0, y: gHeight / 2 - 4)
            g.addChild(grass)
        }

        // Physics
        let groundBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width, height: gHeight))
        groundBody.isDynamic = false
        groundBody.categoryBitMask = Physics.ground
        groundBody.contactTestBitMask = Physics.bird
        ground1.physicsBody = groundBody

        // Ceiling
        let ceiling = SKNode()
        ceiling.position = CGPoint(x: size.width / 2, y: size.height + 20)
        let cBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width, height: 40))
        cBody.isDynamic = false
        cBody.categoryBitMask = Physics.ground
        cBody.contactTestBitMask = Physics.bird
        ceiling.physicsBody = cBody
        addChild(ceiling)
    }

    private func setupBird() {
        bird = SKNode()
        bird.position = CGPoint(x: size.width * 0.28, y: size.height * 0.55)
        bird.zPosition = 3

        // Default bird face
        birdSprite = SKSpriteNode(color: UIColor(red: 1.0, green: 0.82, blue: 0.08, alpha: 1),
                                  size: CGSize(width: birdSize, height: birdSize))
        birdSprite.name = "birdSprite"
        refreshBirdTexture()

        // Eye
        let eye = SKShapeNode(circleOfRadius: 7)
        eye.fillColor = .white
        eye.strokeColor = .clear
        eye.position = CGPoint(x: 10, y: 8)
        eye.name = "defaultEye"

        let pupil = SKShapeNode(circleOfRadius: 4)
        pupil.fillColor = UIColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1)
        pupil.strokeColor = .clear
        pupil.position = CGPoint(x: 1, y: 0)
        eye.addChild(pupil)

        // Beak
        let beak = SKShapeNode()
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 3))
        path.addLine(to: CGPoint(x: 14, y: 0))
        path.addLine(to: CGPoint(x: 0, y: -3))
        path.closeSubpath()
        beak.path = path
        beak.fillColor = UIColor(red: 1.0, green: 0.55, blue: 0.1, alpha: 1)
        beak.strokeColor = .clear
        beak.position = CGPoint(x: birdSize / 2 - 4, y: 0)
        beak.name = "defaultBeak"

        birdSprite.addChild(eye)
        birdSprite.addChild(beak)
        bird.addChild(birdSprite)

        // Physics
        let radius = birdSize / 2 - 4
        let body = SKPhysicsBody(circleOfRadius: radius)
        body.isDynamic = false
        body.allowsRotation = true
        body.categoryBitMask = Physics.bird
        body.contactTestBitMask = Physics.pipe | Physics.ground
        body.collisionBitMask = 0
        bird.physicsBody = body

        addChild(bird)
    }

    func refreshBirdTexture() {
        if let face = FaceManager.shared.savedFace() {
            let tex = SKTexture(image: face)
            birdSprite.texture = tex
            birdSprite.color = .clear
            // Hide default decorations when face is set
            birdSprite.childNode(withName: "defaultEye")?.isHidden = true
            birdSprite.childNode(withName: "defaultBeak")?.isHidden = true
        }
    }

    private func setupScoreLabel() {
        scoreLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        scoreLabel.fontSize = 48
        scoreLabel.fontColor = .white
        scoreLabel.text = "0"
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 80)
        scoreLabel.zPosition = 10
        scoreLabel.shadowOffset = CGSize(width: 2, height: -2)
        addChild(scoreLabel)
    }

    private func setupGetReady() {
        getReadyNode = SKNode()
        getReadyNode.zPosition = 8

        let title = SKLabelNode(fontNamed: "Helvetica-Bold")
        title.text = "Flappy Face"
        title.fontSize = 38
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.72)
        getReadyNode.addChild(title)

        let tap = SKLabelNode(fontNamed: "Helvetica")
        tap.text = "Tap to start"
        tap.fontSize = 22
        tap.fontColor = UIColor(white: 1, alpha: 0.85)
        tap.position = CGPoint(x: size.width / 2, y: size.height * 0.38)
        getReadyNode.addChild(tap)

        // Pulsing animation on tap label
        let fade = SKAction.sequence([.fadeAlpha(to: 0.3, duration: 0.7), .fadeAlpha(to: 1, duration: 0.7)])
        tap.run(.repeatForever(fade))

        // Bird idle bob
        let bob = SKAction.sequence([.moveBy(x: 0, y: 10, duration: 0.5),
                                     .moveBy(x: 0, y: -10, duration: 0.5)])
        bird.run(.repeatForever(bob), withKey: "bob")

        addChild(getReadyNode)
    }

    // MARK: Touch
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        switch state {
        case .ready:
            startGame()
        case .playing:
            flap()
        case .dead:
            break
        }
    }

    // MARK: Game flow
    private func startGame() {
        state = .playing
        getReadyNode.removeFromParent()
        bird.removeAction(forKey: "bob")
        bird.physicsBody?.isDynamic = true
        flap()
        run(.repeatForever(.sequence([.wait(forDuration: pipeInterval), .run { [weak self] in self?.spawnPipe() }])),
            withKey: "pipes")
        startGroundScroll()
    }

    private func flap() {
        guard state == .playing else { return }
        bird.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
        bird.physicsBody?.applyImpulse(CGVector(dx: 0, dy: flapImpulse))
        // Wing flap visual
        let flap = SKAction.sequence([.scaleY(to: 0.7, duration: 0.07), .scaleY(to: 1, duration: 0.07)])
        birdSprite.run(flap)
    }

    private func startGroundScroll() {
        let distance = size.width
        let duration = TimeInterval(distance / abs(pipeSpeed))
        let move = SKAction.moveBy(x: -distance, y: 0, duration: duration)
        let reset = SKAction.moveBy(x: distance, y: 0, duration: 0)
        for g in [ground1!, ground2!] {
            g.run(.repeatForever(.sequence([move, reset])))
        }
    }

    // MARK: Pipe spawning
    private func spawnPipe() {
        guard state == .playing else { return }
        let pipeWidth: CGFloat = 60
        let minY = groundHeight + pipeGap / 2 + 50
        let maxY = size.height - pipeGap / 2 - 40
        let gapCenterY = CGFloat.random(in: minY...maxY)

        let pipeColor = UIColor(red: 0.26, green: 0.72, blue: 0.12, alpha: 1)
        let capH: CGFloat = 28

        let container = SKNode()
        container.zPosition = 2

        // Bottom pipe
        let bottomH = gapCenterY - pipeGap / 2 - groundHeight
        let bottomPipe = makePipe(color: pipeColor, width: pipeWidth, height: bottomH, capHeight: capH, flipped: false)
        bottomPipe.position = CGPoint(x: 0, y: groundHeight + bottomH / 2)

        // Top pipe
        let topH = size.height - (gapCenterY + pipeGap / 2)
        let topPipe = makePipe(color: pipeColor, width: pipeWidth, height: topH, capHeight: capH, flipped: true)
        topPipe.position = CGPoint(x: 0, y: size.height - topH / 2)

        // Score sensor
        let sensor = SKNode()
        sensor.position = CGPoint(x: pipeWidth / 2 + 1, y: gapCenterY)
        let sBody = SKPhysicsBody(rectangleOf: CGSize(width: 2, height: pipeGap))
        sBody.isDynamic = false
        sBody.categoryBitMask = Physics.score
        sBody.contactTestBitMask = Physics.bird
        sBody.collisionBitMask = 0
        sensor.physicsBody = sBody

        container.addChild(bottomPipe)
        container.addChild(topPipe)
        container.addChild(sensor)
        container.position = CGPoint(x: size.width + pipeWidth / 2, y: 0)
        addChild(container)

        let travel = size.width + pipeWidth + 20
        let duration = TimeInterval(travel / abs(pipeSpeed))
        container.run(.sequence([
            .moveBy(x: -travel, y: 0, duration: duration),
            .removeFromParent()
        ]))
    }

    private func makePipe(color: UIColor, width: CGFloat, height: CGFloat, capHeight: CGFloat, flipped: Bool) -> SKNode {
        let node = SKNode()

        let body = SKSpriteNode(color: color, size: CGSize(width: width - 8, height: height))
        body.position = .zero
        // Physics on body
        let bBody = SKPhysicsBody(rectangleOf: body.size)
        bBody.isDynamic = false
        bBody.categoryBitMask = Physics.pipe
        bBody.contactTestBitMask = Physics.bird
        bBody.collisionBitMask = 0
        body.physicsBody = bBody

        let cap = SKSpriteNode(color: color, size: CGSize(width: width, height: capHeight))
        let capY: CGFloat = flipped ? -(height / 2 - capHeight / 2) : (height / 2 - capHeight / 2)
        cap.position = CGPoint(x: 0, y: capY)

        let capBody = SKPhysicsBody(rectangleOf: cap.size)
        capBody.isDynamic = false
        capBody.categoryBitMask = Physics.pipe
        capBody.contactTestBitMask = Physics.bird
        capBody.collisionBitMask = 0
        cap.physicsBody = capBody

        // Dark border
        let border = SKShapeNode(rect: CGRect(x: -cap.size.width/2, y: -capHeight/2,
                                              width: cap.size.width, height: capHeight), cornerRadius: 3)
        border.strokeColor = UIColor(red: 0.15, green: 0.55, blue: 0.05, alpha: 1)
        border.fillColor = .clear
        border.lineWidth = 2
        cap.addChild(border)

        node.addChild(body)
        node.addChild(cap)

        if flipped {
            node.yScale = -1
        }

        return node
    }

    // MARK: Rotation
    override func update(_ currentTime: TimeInterval) {
        guard state == .playing else { return }
        if let vel = bird.physicsBody?.velocity.dy {
            let angle = max(-CGFloat.pi / 2, min(CGFloat.pi / 4, vel / 600))
            bird.zRotation = angle
        }
    }

    // MARK: Collision
    func didBegin(_ contact: SKPhysicsContact) {
        let masks = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask

        if masks == Physics.bird | Physics.score {
            incrementScore()
            return
        }
        if masks & (Physics.pipe | Physics.ground) != 0 && state == .playing {
            die()
        }
    }

    private func incrementScore() {
        score += 1
        scoreLabel.text = "\(score)"
        let pop = SKAction.sequence([.scale(to: 1.4, duration: 0.08), .scale(to: 1, duration: 0.08)])
        scoreLabel.run(pop)
        // Haptic
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    private func die() {
        state = .dead
        // Death haptic
        let notify = UINotificationFeedbackGenerator()
        notify.notificationOccurred(.error)
        removeAction(forKey: "pipes")
        ground1.removeAllActions()
        ground2.removeAllActions()
        bird.removeAllActions()

        // Flash
        let flash = SKSpriteNode(color: .white, size: size)
        flash.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flash.zPosition = 20
        flash.alpha = 0.8
        addChild(flash)
        flash.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()]))

        // Drop bird
        bird.physicsBody?.isDynamic = true
        bird.physicsBody?.velocity = CGVector(dx: 0, dy: -100)
        bird.zRotation = -CGFloat.pi / 2

        // Stop all pipe containers
        enumerateChildNodes(withName: "//*") { node, _ in
            node.removeAction(forKey: "move")
        }

        ScoreManager.shared.save(score: self.score)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.showGameOver()
        }
    }

    private func showGameOver() {
        let panel = SKNode()
        panel.zPosition = 15

        let bg = SKShapeNode(rect: CGRect(x: -120, y: -90, width: 240, height: 180), cornerRadius: 12)
        bg.fillColor = UIColor(red: 0.97, green: 0.93, blue: 0.75, alpha: 1)
        bg.strokeColor = UIColor(red: 0.7, green: 0.55, blue: 0.25, alpha: 1)
        bg.lineWidth = 3
        panel.addChild(bg)

        let title = SKLabelNode(fontNamed: "Helvetica-Bold")
        title.text = "Game Over"
        title.fontSize = 30
        title.fontColor = UIColor(red: 0.6, green: 0.1, blue: 0.1, alpha: 1)
        title.position = CGPoint(x: 0, y: 45)
        panel.addChild(title)

        let scoreLbl = SKLabelNode(fontNamed: "Helvetica-Bold")
        scoreLbl.text = "Score: \(score)"
        scoreLbl.fontSize = 24
        scoreLbl.fontColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1)
        scoreLbl.position = CGPoint(x: 0, y: 10)
        panel.addChild(scoreLbl)

        let best = ScoreManager.shared.highScore()
        let bestLbl = SKLabelNode(fontNamed: "Helvetica")
        bestLbl.text = "Best: \(best)"
        bestLbl.fontSize = 20
        bestLbl.fontColor = UIColor(red: 0.4, green: 0.4, blue: 0.1, alpha: 1)
        bestLbl.position = CGPoint(x: 0, y: -18)
        panel.addChild(bestLbl)

        // Medal
        let medal = SKLabelNode(fontNamed: "Helvetica")
        medal.fontSize = 36
        medal.position = CGPoint(x: 90, y: 18)
        if score >= 40      { medal.text = "🏆" }
        else if score >= 20 { medal.text = "🥇" }
        else if score >= 10 { medal.text = "🥈" }
        else if score >= 5  { medal.text = "🥉" }
        panel.addChild(medal)

        let restart = SKLabelNode(fontNamed: "Helvetica-Bold")
        restart.text = "Tap to play again"
        restart.fontSize = 18
        restart.fontColor = UIColor(red: 0.2, green: 0.55, blue: 0.9, alpha: 1)
        restart.position = CGPoint(x: 0, y: -58)
        restart.name = "restart"
        let blink = SKAction.sequence([.fadeAlpha(to: 0.4, duration: 0.5), .fadeAlpha(to: 1, duration: 0.5)])
        restart.run(.repeatForever(blink))
        panel.addChild(restart)

        panel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 20)
        panel.setScale(0)
        addChild(panel)
        panel.run(.sequence([.scale(to: 1.1, duration: 0.15), .scale(to: 1, duration: 0.1)]))
        gameOverNode = panel

        // Re-enable touch to restart
        isUserInteractionEnabled = true
        // Override touchesBegan to restart
        let overlay = SKShapeNode(rect: CGRect(origin: .zero, size: size))
        overlay.fillColor = .clear
        overlay.strokeColor = .clear
        overlay.zPosition = 16
        overlay.name = "restartOverlay"
        addChild(overlay)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if state == .dead {
            restartGame()
        }
    }

    private func restartGame() {
        let scene = GameScene(size: size)
        scene.scaleMode = scaleMode
        scene.gameDelegate = gameDelegate
        view?.presentScene(scene, transition: .fade(withDuration: 0.3))
    }
}

// MARK: - Delegate
protocol GameSceneDelegate: AnyObject {
    func gameSceneDidRequestMenu(_ scene: GameScene)
}
