import SpriteKit

protocol GameSceneDelegate: AnyObject {
    func gameDidEnd(score: Int)
}

class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Physics Categories
    struct PhysicsCategory {
        static let bird: UInt32     = 0x1 << 0
        static let pipe: UInt32     = 0x1 << 1
        static let ground: UInt32   = 0x1 << 2
        static let scoreZone: UInt32 = 0x1 << 3
    }

    // MARK: - Constants
    private let gravity: CGFloat = -8.0
    private let flapImpulse: CGFloat = 280.0
    private let birdSize: CGFloat = 50.0
    private let pipeWidth: CGFloat = 70.0
    private let pipeSpeed: TimeInterval = 3.5
    private let pipeSpawnInterval: TimeInterval = 1.8
    private let groundHeight: CGFloat = 80.0

    private var pipeGap: CGFloat = 170.0
    private var currentPipeSpeed: TimeInterval = 3.5

    // MARK: - Nodes
    private var bird: SKSpriteNode!
    private var groundNode1: SKSpriteNode!
    private var groundNode2: SKSpriteNode!
    private var scoreLabel: SKLabelNode!
    private var scoreShadow: SKLabelNode!
    private var flashOverlay: SKSpriteNode!

    // MARK: - State
    private var score: Int = 0
    private var isGameActive = false
    private var isGameOver = false
    private var pipeSpawnTimer: Timer?
    weak var gameDelegate: GameSceneDelegate?

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        setupScene()
        setupBird()
        setupGround()
        setupScoreLabel()
        setupFlashOverlay()
        startGame()
    }

    // MARK: - Setup

    private func setupScene() {
        backgroundColor = SKColor(red: 0.44, green: 0.78, blue: 0.96, alpha: 1.0)
        physicsWorld.gravity = CGVector(dx: 0, dy: gravity)
        physicsWorld.contactDelegate = self

        // Sky gradient background
        let bgSize = CGSize(width: size.width, height: size.height)
        let bgNode = SKSpriteNode(color: .clear, size: bgSize)
        bgNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bgNode.zPosition = -10

        let topColor = CIColor(red: 0.30, green: 0.75, blue: 0.93)
        let bottomColor = CIColor(red: 0.66, green: 0.90, blue: 0.96)
        let gradientTexture = createGradientTexture(size: bgSize, topColor: topColor, bottomColor: bottomColor)
        bgNode.texture = gradientTexture
        addChild(bgNode)

        // Clouds
        addClouds()

        // Boundary walls (ceiling)
        let ceiling = SKNode()
        ceiling.position = CGPoint(x: size.width / 2, y: size.height + 20)
        ceiling.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width, height: 1))
        ceiling.physicsBody?.isDynamic = false
        ceiling.physicsBody?.categoryBitMask = PhysicsCategory.ground
        ceiling.physicsBody?.contactTestBitMask = PhysicsCategory.bird
        addChild(ceiling)
    }

    private func createGradientTexture(size: CGSize, topColor: CIColor, bottomColor: CIColor) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let colors = [
                UIColor(ciColor: topColor).cgColor,
                UIColor(ciColor: bottomColor).cgColor
            ]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                       colors: colors as CFArray,
                                       locations: [0.0, 1.0])!
            ctx.cgContext.drawLinearGradient(gradient,
                                            start: CGPoint(x: 0, y: 0),
                                            end: CGPoint(x: 0, y: size.height),
                                            options: [])
        }
        return SKTexture(image: image)
    }

    private func addClouds() {
        let cloudPositions: [(x: CGFloat, y: CGFloat, scale: CGFloat)] = [
            (0.2, 0.75, 1.0),
            (0.6, 0.85, 0.8),
            (0.85, 0.7, 1.2),
            (0.4, 0.65, 0.7),
        ]
        for (i, pos) in cloudPositions.enumerated() {
            let cloud = createCloudNode()
            cloud.position = CGPoint(x: size.width * pos.x, y: size.height * pos.y)
            cloud.setScale(pos.scale)
            cloud.zPosition = -5
            cloud.alpha = 0.7
            addChild(cloud)

            // Gentle horizontal drift
            let moveLeft = SKAction.moveBy(x: -size.width - 100, y: 0, duration: 25 + Double(i) * 5)
            let reset = SKAction.moveBy(x: size.width + 100, y: 0, duration: 0)
            cloud.run(SKAction.repeatForever(SKAction.sequence([moveLeft, reset])))
        }
    }

    private func createCloudNode() -> SKShapeNode {
        let cloud = SKShapeNode()
        let path = CGMutablePath()
        path.addEllipse(in: CGRect(x: -30, y: -10, width: 60, height: 25))
        path.addEllipse(in: CGRect(x: -15, y: 0, width: 40, height: 20))
        path.addEllipse(in: CGRect(x: -40, y: -8, width: 35, height: 18))
        cloud.path = path
        cloud.fillColor = .white
        cloud.strokeColor = .clear
        return cloud
    }

    private func setupBird() {
        let texture = FaceManager.shared.getTexture()
        bird = SKSpriteNode(texture: texture, size: CGSize(width: birdSize, height: birdSize))
        bird.position = CGPoint(x: size.width * 0.3, y: size.height * 0.5)
        bird.zPosition = 10

        bird.physicsBody = SKPhysicsBody(circleOfRadius: birdSize / 2.2)
        bird.physicsBody?.isDynamic = true
        bird.physicsBody?.allowsRotation = false
        bird.physicsBody?.categoryBitMask = PhysicsCategory.bird
        bird.physicsBody?.contactTestBitMask = PhysicsCategory.pipe | PhysicsCategory.ground | PhysicsCategory.scoreZone
        bird.physicsBody?.collisionBitMask = PhysicsCategory.ground

        addChild(bird)
    }

    private func setupGround() {
        // Ground visual
        let groundColor = SKColor(red: 0.85, green: 0.75, blue: 0.45, alpha: 1.0)
        let grassColor = SKColor(red: 0.3, green: 0.7, blue: 0.2, alpha: 1.0)

        func makeGroundSprite() -> SKSpriteNode {
            let groundSize = CGSize(width: size.width + 4, height: groundHeight)
            let renderer = UIGraphicsImageRenderer(size: groundSize)
            let image = renderer.image { ctx in
                // Dirt
                UIColor(cgColor: groundColor.cgColor).setFill()
                ctx.fill(CGRect(origin: .zero, size: groundSize))

                // Grass top
                UIColor(cgColor: grassColor.cgColor).setFill()
                ctx.fill(CGRect(x: 0, y: 0, width: groundSize.width, height: 20))

                // Grass line detail
                UIColor(red: 0.2, green: 0.55, blue: 0.15, alpha: 1.0).setStroke()
                let path = UIBezierPath()
                var x: CGFloat = 0
                while x < groundSize.width {
                    path.move(to: CGPoint(x: x, y: 20))
                    path.addLine(to: CGPoint(x: x + 5, y: 12))
                    x += 12
                }
                path.lineWidth = 2
                path.stroke()
            }
            let node = SKSpriteNode(texture: SKTexture(image: image), size: groundSize)
            node.zPosition = 5
            return node
        }

        groundNode1 = makeGroundSprite()
        groundNode1.position = CGPoint(x: size.width / 2, y: groundHeight / 2)
        addChild(groundNode1)

        groundNode2 = makeGroundSprite()
        groundNode2.position = CGPoint(x: size.width / 2 + size.width, y: groundHeight / 2)
        addChild(groundNode2)

        // Ground physics
        let groundBody = SKNode()
        groundBody.position = CGPoint(x: size.width / 2, y: groundHeight)
        groundBody.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width * 2, height: 2))
        groundBody.physicsBody?.isDynamic = false
        groundBody.physicsBody?.categoryBitMask = PhysicsCategory.ground
        groundBody.physicsBody?.contactTestBitMask = PhysicsCategory.bird
        addChild(groundBody)
    }

    private func setupScoreLabel() {
        scoreShadow = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        scoreShadow.fontSize = 52
        scoreShadow.fontColor = SKColor(red: 0, green: 0, blue: 0, alpha: 0.3)
        scoreShadow.position = CGPoint(x: size.width / 2 + 2, y: size.height - 100 - 2)
        scoreShadow.zPosition = 20
        scoreShadow.text = "0"
        addChild(scoreShadow)

        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        scoreLabel.fontSize = 52
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 100)
        scoreLabel.zPosition = 21
        scoreLabel.text = "0"
        addChild(scoreLabel)
    }

    private func setupFlashOverlay() {
        flashOverlay = SKSpriteNode(color: .white, size: size)
        flashOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flashOverlay.zPosition = 100
        flashOverlay.alpha = 0
        addChild(flashOverlay)
    }

    // MARK: - Game Flow

    private func startGame() {
        isGameActive = true
        isGameOver = false
        score = 0
        updateScoreDisplay()
        currentPipeSpeed = pipeSpeed
        pipeGap = 170.0

        // Idle bob animation until first tap
        let bobUp = SKAction.moveBy(x: 0, y: 8, duration: 0.4)
        bobUp.timingMode = .easeInEaseOut
        let bobDown = bobUp.reversed()
        bird.run(SKAction.repeatForever(SKAction.sequence([bobUp, bobDown])), withKey: "bob")
        bird.physicsBody?.isDynamic = false

        // Wait for first tap to actually begin
    }

    private func firstFlap() {
        bird.removeAction(forKey: "bob")
        bird.physicsBody?.isDynamic = true
        flap()
        startSpawningPipes()
    }

    private func flap() {
        bird.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
        bird.physicsBody?.applyImpulse(CGVector(dx: 0, dy: flapImpulse))
    }

    private func startSpawningPipes() {
        let spawn = SKAction.run { [weak self] in
            self?.spawnPipePair()
        }
        let wait = SKAction.wait(forDuration: pipeSpawnInterval)
        run(SKAction.repeatForever(SKAction.sequence([spawn, wait])), withKey: "spawnPipes")
    }

    private func spawnPipePair() {
        let playableHeight = size.height - groundHeight
        let minTopHeight: CGFloat = playableHeight * 0.15
        let maxTopHeight: CGFloat = playableHeight * 0.65

        let topHeight = CGFloat.random(in: minTopHeight...maxTopHeight)
        let bottomPipeY = topHeight + pipeGap + groundHeight

        // Top pipe (hangs from top)
        let topPipeHeight = size.height - bottomPipeY
        let topPipe = createPipeNode(width: pipeWidth, height: topPipeHeight, isTop: true)
        topPipe.position = CGPoint(x: size.width + pipeWidth, y: size.height - topPipeHeight / 2)
        topPipe.zPosition = 4
        addChild(topPipe)

        // Bottom pipe (sits on ground)
        let bottomPipeHeight = topHeight + groundHeight
        let bottomPipe = createPipeNode(width: pipeWidth, height: bottomPipeHeight, isTop: false)
        bottomPipe.position = CGPoint(x: size.width + pipeWidth, y: bottomPipeHeight / 2)
        bottomPipe.zPosition = 4
        addChild(bottomPipe)

        // Score zone (invisible trigger between pipes)
        let scoreZone = SKNode()
        scoreZone.position = CGPoint(x: size.width + pipeWidth + pipeWidth / 2,
                                      y: groundHeight + topHeight + pipeGap / 2)
        scoreZone.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 2, height: pipeGap))
        scoreZone.physicsBody?.isDynamic = false
        scoreZone.physicsBody?.categoryBitMask = PhysicsCategory.scoreZone
        scoreZone.physicsBody?.contactTestBitMask = PhysicsCategory.bird
        scoreZone.name = "scoreZone"
        addChild(scoreZone)

        // Movement
        let moveDistance = size.width + pipeWidth * 3
        let movePipes = SKAction.moveBy(x: -moveDistance, y: 0, duration: currentPipeSpeed * Double(moveDistance / size.width))
        let removePipes = SKAction.removeFromParent()
        let pipeSequence = SKAction.sequence([movePipes, removePipes])

        topPipe.run(pipeSequence)
        bottomPipe.run(pipeSequence)
        scoreZone.run(pipeSequence)
    }

    private func createPipeNode(width: CGFloat, height: CGFloat, isTop: Bool) -> SKSpriteNode {
        let capHeight: CGFloat = 26
        let capOverhang: CGFloat = 6
        let pipeColor = UIColor(red: 0.30, green: 0.72, blue: 0.20, alpha: 1.0)
        let pipeDarkColor = UIColor(red: 0.22, green: 0.58, blue: 0.15, alpha: 1.0)
        let pipeHighlightColor = UIColor(red: 0.45, green: 0.82, blue: 0.35, alpha: 1.0)
        let capColor = UIColor(red: 0.25, green: 0.65, blue: 0.18, alpha: 1.0)

        let totalSize = CGSize(width: width + capOverhang * 2, height: height)
        let renderer = UIGraphicsImageRenderer(size: totalSize)
        let image = renderer.image { ctx in
            let pipeBodyRect = CGRect(x: capOverhang, y: 0, width: width, height: height)

            // Pipe body
            pipeColor.setFill()
            ctx.fill(pipeBodyRect)

            // Left shadow on pipe body
            pipeDarkColor.setFill()
            ctx.fill(CGRect(x: capOverhang, y: 0, width: 6, height: height))

            // Right highlight on pipe body
            pipeHighlightColor.setFill()
            ctx.fill(CGRect(x: capOverhang + width - 8, y: 0, width: 8, height: height))

            // Cap
            let capY: CGFloat = isTop ? height - capHeight : 0
            let capRect = CGRect(x: 0, y: capY, width: width + capOverhang * 2, height: capHeight)

            capColor.setFill()
            let capPath = UIBezierPath(roundedRect: capRect, cornerRadius: 3)
            capPath.fill()

            // Cap highlight
            pipeHighlightColor.setFill()
            ctx.fill(CGRect(x: capRect.maxX - 10, y: capY, width: 10, height: capHeight))

            // Cap shadow
            pipeDarkColor.setFill()
            ctx.fill(CGRect(x: 0, y: capY, width: 6, height: capHeight))
        }

        let node = SKSpriteNode(texture: SKTexture(image: image), size: totalSize)
        node.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: width, height: height))
        node.physicsBody?.isDynamic = false
        node.physicsBody?.categoryBitMask = PhysicsCategory.pipe
        node.physicsBody?.contactTestBitMask = PhysicsCategory.bird

        return node
    }

    private func endGame() {
        guard !isGameOver else { return }
        isGameOver = true
        isGameActive = false

        // Stop spawning
        removeAction(forKey: "spawnPipes")

        // Stop all pipe movement
        enumerateChildNodes(withName: "//") { node, _ in
            node.removeAllActions()
        }

        // Flash effect
        flashOverlay.alpha = 0.8
        flashOverlay.run(SKAction.fadeOut(withDuration: 0.3))

        // Bird death fall
        bird.physicsBody?.velocity = CGVector(dx: 0, dy: 200)
        bird.physicsBody?.collisionBitMask = PhysicsCategory.ground

        // Notify delegate after brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.gameDelegate?.gameDidEnd(score: self.score)
        }
    }

    // MARK: - Update

    override func update(_ currentTime: TimeInterval) {
        guard isGameActive else { return }

        // Bird rotation based on velocity
        if let velocity = bird.physicsBody?.velocity.dy {
            let rotation = max(min(velocity * 0.002, 0.5), -1.2)
            bird.zRotation = rotation
        }

        // Scroll ground
        let groundSpeed: CGFloat = 2.5
        groundNode1.position.x -= groundSpeed
        groundNode2.position.x -= groundSpeed

        if groundNode1.position.x <= -size.width / 2 {
            groundNode1.position.x = groundNode2.position.x + size.width
        }
        if groundNode2.position.x <= -size.width / 2 {
            groundNode2.position.x = groundNode1.position.x + size.width
        }

        // Difficulty progression
        if score == 10 {
            currentPipeSpeed = max(currentPipeSpeed - 0.3, 2.0)
            pipeGap = max(pipeGap - 10, 130)
        } else if score == 20 {
            currentPipeSpeed = max(currentPipeSpeed - 0.3, 1.8)
            pipeGap = max(pipeGap - 10, 120)
        }
    }

    // MARK: - Input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isGameOver else { return }

        if bird.physicsBody?.isDynamic == false {
            firstFlap()
        } else if isGameActive {
            flap()
        }
    }

    // MARK: - Physics Contact

    func didBegin(_ contact: SKPhysicsContact) {
        let bodyA = contact.bodyA
        let bodyB = contact.bodyB

        let collision = bodyA.categoryBitMask | bodyB.categoryBitMask

        if collision == PhysicsCategory.bird | PhysicsCategory.scoreZone {
            // Score!
            let scoreNode = (bodyA.categoryBitMask == PhysicsCategory.scoreZone) ? bodyA.node : bodyB.node
            scoreNode?.removeFromParent()
            score += 1
            updateScoreDisplay()

            // Brief scale pop on score label
            scoreLabel.run(SKAction.sequence([
                SKAction.scale(to: 1.3, duration: 0.1),
                SKAction.scale(to: 1.0, duration: 0.1)
            ]))
            scoreShadow.run(SKAction.sequence([
                SKAction.scale(to: 1.3, duration: 0.1),
                SKAction.scale(to: 1.0, duration: 0.1)
            ]))
        } else if collision == PhysicsCategory.bird | PhysicsCategory.pipe ||
                    collision == PhysicsCategory.bird | PhysicsCategory.ground {
            endGame()
        }
    }

    private func updateScoreDisplay() {
        scoreLabel.text = "\(score)"
        scoreShadow.text = "\(score)"
    }
}
