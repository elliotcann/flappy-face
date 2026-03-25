import SpriteKit
import UIKit

class MenuScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.49, green: 0.78, blue: 0.97, alpha: 1)
        setupUI()
    }

    private func setupUI() {
        // Title
        let title = SKLabelNode(fontNamed: "Helvetica-Bold")
        title.text = "Flappy Face"
        title.fontSize = 44
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.72)
        title.zPosition = 5
        addChild(title)

        // Shadow
        let shadow = SKLabelNode(fontNamed: "Helvetica-Bold")
        shadow.text = "Flappy Face"
        shadow.fontSize = 44
        shadow.fontColor = UIColor(red: 0.2, green: 0.45, blue: 0.7, alpha: 0.6)
        shadow.position = CGPoint(x: size.width / 2 + 3, y: size.height * 0.72 - 3)
        shadow.zPosition = 4
        addChild(shadow)

        // Bird preview
        let birdNode = makeBirdPreview()
        birdNode.position = CGPoint(x: size.width / 2, y: size.height * 0.53)
        addChild(birdNode)

        let bob = SKAction.sequence([.moveBy(x: 0, y: 12, duration: 0.55),
                                     .moveBy(x: 0, y: -12, duration: 0.55)])
        birdNode.run(.repeatForever(bob))

        // Play button
        addButton(text: "Play", name: "play",
                  position: CGPoint(x: size.width / 2, y: size.height * 0.33),
                  color: UIColor(red: 0.25, green: 0.75, blue: 0.2, alpha: 1))

        // Change Face button
        addButton(text: "Change Face", name: "changeFace",
                  position: CGPoint(x: size.width / 2, y: size.height * 0.22),
                  color: UIColor(red: 0.2, green: 0.5, blue: 0.9, alpha: 1))

        // High Scores button
        addButton(text: "High Scores", name: "highScores",
                  position: CGPoint(x: size.width / 2, y: size.height * 0.11),
                  color: UIColor(red: 0.85, green: 0.55, blue: 0.1, alpha: 1))
    }

    private func makeBirdPreview() -> SKNode {
        let node = SKNode()
        let size: CGFloat = 60

        if let face = FaceManager.shared.savedFace() {
            let sprite = SKSpriteNode(texture: SKTexture(image: face),
                                      size: CGSize(width: size, height: size))
            node.addChild(sprite)
        } else {
            let sprite = SKSpriteNode(color: UIColor(red: 1.0, green: 0.82, blue: 0.08, alpha: 1),
                                      size: CGSize(width: size, height: size))
            let eye = SKShapeNode(circleOfRadius: 7)
            eye.fillColor = .white
            eye.strokeColor = .clear
            eye.position = CGPoint(x: 10, y: 8)
            let pupil = SKShapeNode(circleOfRadius: 4)
            pupil.fillColor = .black
            pupil.strokeColor = .clear
            pupil.position = CGPoint(x: 1, y: 0)
            eye.addChild(pupil)
            sprite.addChild(eye)
            node.addChild(sprite)
        }
        return node
    }

    private func addButton(text: String, name: String, position: CGPoint, color: UIColor) {
        let bg = SKShapeNode(rect: CGRect(x: -100, y: -22, width: 200, height: 44), cornerRadius: 22)
        bg.fillColor = color
        bg.strokeColor = color.withAlphaComponent(0.5)
        bg.lineWidth = 2
        bg.position = position
        bg.zPosition = 5
        bg.name = name

        let label = SKLabelNode(fontNamed: "Helvetica-Bold")
        label.text = text
        label.fontSize = 20
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.name = name
        bg.addChild(label)

        addChild(bg)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        let nodes = self.nodes(at: loc)
        for node in nodes {
            switch node.name {
            case "play":
                let scene = GameScene(size: size)
                scene.scaleMode = scaleMode
                view?.presentScene(scene, transition: .fade(withDuration: 0.3))
            case "changeFace":
                NotificationCenter.default.post(name: .showFacePicker, object: nil)
            case "highScores":
                NotificationCenter.default.post(name: .showHighScores, object: nil)
            default:
                break
            }
        }
    }
}

extension Notification.Name {
    static let showFacePicker  = Notification.Name("showFacePicker")
    static let showHighScores  = Notification.Name("showHighScores")
}
