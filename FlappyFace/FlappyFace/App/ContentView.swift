import SwiftUI

struct ContentView: View {
    @StateObject private var gameState = GameStateManager()

    var body: some View {
        ZStack {
            switch gameState.currentScreen {
            case .start:
                StartScreenView(gameState: gameState)
                    .transition(.opacity)

            case .playing:
                GameViewRepresentable { score in
                    gameState.gameOver(score: score)
                }
                .ignoresSafeArea()
                .transition(.opacity)

            case .gameOver:
                GameViewRepresentable { _ in }
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                GameOverView(gameState: gameState)
                    .transition(.opacity)

            case .highScores:
                HighScoresView(gameState: gameState)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: gameState.currentScreen)
    }
}
