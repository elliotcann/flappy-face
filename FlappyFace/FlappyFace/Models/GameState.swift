import SwiftUI
import Combine

enum AppScreen: Equatable {
    case start
    case playing
    case gameOver
    case highScores
}

class GameStateManager: ObservableObject {
    @Published var currentScreen: AppScreen = .start
    @Published var faceImage: UIImage?
    @Published var lastScore: Int = 0

    func startGame() {
        lastScore = 0
        currentScreen = .playing
    }

    func gameOver(score: Int) {
        lastScore = score
        currentScreen = .gameOver
    }

    func goToStart() {
        currentScreen = .start
    }

    func showHighScores() {
        currentScreen = .highScores
    }
}
