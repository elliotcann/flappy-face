import UIKit
import SpriteKit

class GameViewController: UIViewController {

    private var skView: SKView!

    override func viewDidLoad() {
        super.viewDidLoad()

        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(skView)

        skView.ignoresSiblingOrder = true

        presentMenu()

        NotificationCenter.default.addObserver(self, selector: #selector(showFacePicker),
                                               name: .showFacePicker, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(showHighScores),
                                               name: .showHighScores, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(faceUpdated),
                                               name: .faceDidUpdate, object: nil)
    }

    private func presentMenu() {
        let scene = MenuScene(size: skView.bounds.size)
        scene.scaleMode = .aspectFill
        skView.presentScene(scene)
    }

    @objc private func showFacePicker() {
        let vc = FacePickerViewController()
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }

    @objc private func showHighScores() {
        let vc = HighScoresViewController()
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }

    @objc private func faceUpdated() {
        // If currently on menu, refresh to show new face
        if let menu = skView.scene as? MenuScene {
            let newMenu = MenuScene(size: menu.size)
            newMenu.scaleMode = menu.scaleMode
            skView.presentScene(newMenu, transition: .crossFade(withDuration: 0.3))
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}
