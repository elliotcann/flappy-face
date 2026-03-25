import SwiftUI

struct GameOverView: View {
    @ObservedObject var gameState: GameStateManager
    @State private var playerName: String = ""
    @State private var hasSaved = false
    @State private var scores: [ScoreEntry] = []
    @State private var showContent = false

    var body: some View {
        ZStack {
            // Dark overlay
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Game Over title
                Text("GAME OVER")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(.red)
                    .shadow(color: .black.opacity(0.5), radius: 3, x: 2, y: 2)

                // Score card
                VStack(spacing: 12) {
                    Text("Score")
                        .font(.headline)
                        .foregroundColor(.gray)

                    Text("\(gameState.lastScore)")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundColor(.white)

                    if ScoreManager.shared.isHighScore(gameState.lastScore) && !hasSaved {
                        // New high score entry
                        VStack(spacing: 10) {
                            Text("NEW HIGH SCORE!")
                                .font(.headline)
                                .foregroundColor(.yellow)

                            TextField("Enter your name", text: $playerName)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 220)
                                .multilineTextAlignment(.center)

                            Button(action: saveScore) {
                                Text("Save Score")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 10)
                                    .background(Capsule().fill(Color.orange))
                            }
                            .disabled(playerName.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }

                    if hasSaved || !ScoreManager.shared.isHighScore(gameState.lastScore) {
                        // Show mini leaderboard
                        VStack(spacing: 4) {
                            Text("Top Scores")
                                .font(.headline)
                                .foregroundColor(.yellow)
                                .padding(.top, 8)

                            ForEach(Array(scores.prefix(5).enumerated()), id: \.element.id) { index, entry in
                                HStack {
                                    Text("#\(index + 1)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .frame(width: 30, alignment: .leading)
                                    Text(entry.name)
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("\(entry.score)")
                                        .foregroundColor(.yellow)
                                        .fontWeight(.bold)
                                }
                                .font(.subheadline)
                                .padding(.horizontal, 16)
                            }

                            if scores.isEmpty {
                                Text("No scores yet")
                                    .foregroundColor(.gray)
                                    .font(.subheadline)
                            }
                        }
                    }
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(white: 0.15))
                        .shadow(radius: 10)
                )
                .padding(.horizontal, 30)

                // Buttons
                HStack(spacing: 20) {
                    Button(action: { gameState.startGame() }) {
                        VStack(spacing: 4) {
                            Image(systemName: "play.fill")
                                .font(.title2)
                            Text("Play Again")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(width: 110, height: 65)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.green)
                        )
                    }

                    Button(action: { gameState.goToStart() }) {
                        VStack(spacing: 4) {
                            Image(systemName: "camera.fill")
                                .font(.title2)
                            Text("Change Face")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(width: 110, height: 65)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.orange)
                        )
                    }
                }
            }
            .scaleEffect(showContent ? 1.0 : 0.5)
            .opacity(showContent ? 1.0 : 0.0)
        }
        .onAppear {
            scores = ScoreManager.shared.getScores()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showContent = true
            }
        }
    }

    private func saveScore() {
        let name = playerName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        ScoreManager.shared.addScore(name: name, score: gameState.lastScore)
        scores = ScoreManager.shared.getScores()
        hasSaved = true
    }
}
