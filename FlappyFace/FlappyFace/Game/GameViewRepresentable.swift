import SwiftUI

struct GameViewRepresentable: UIViewControllerRepresentable {
    let onGameOver: (Int) -> Void

    func makeUIViewController(context: Context) -> GameViewController {
        let vc = GameViewController()
        vc.onGameOver = onGameOver
        return vc
    }

    func updateUIViewController(_ uiViewController: GameViewController, context: Context) {
    }
}
