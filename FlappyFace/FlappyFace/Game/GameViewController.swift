import UIKit
import SpriteKit

class GameViewController: UIViewController {

    var gameScene: GameScene?
    var onGameOver: ((Int) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        let skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(skView)

        let scene = GameScene(size: CGSize(width: 400, height: 700))
        scene.scaleMode = .aspectFill
        scene.gameDelegate = self

        self.gameScene = scene
        skView.presentScene(scene)
        skView.ignoresSiblingOrder = true
    }

    override var prefersStatusBarHidden: Bool { true }
}

extension GameViewController: GameSceneDelegate {
    func gameDidEnd(score: Int) {
        onGameOver?(score)
    }
}
