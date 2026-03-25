import SwiftUI

struct HighScoresView: View {
    @ObservedObject var gameState: GameStateManager
    @State private var scores: [ScoreEntry] = []

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.15, green: 0.15, blue: 0.3)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // Header
                HStack {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                        .font(.largeTitle)
                    Text("HIGH SCORES")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                .padding(.top, 50)

                // Scores list
                if scores.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No scores yet!")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("Play a game to set a high score")
                            .font(.subheadline)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(Array(scores.enumerated()), id: \.element.id) { index, entry in
                                HStack(spacing: 12) {
                                    // Rank
                                    ZStack {
                                        Circle()
                                            .fill(rankColor(index))
                                            .frame(width: 36, height: 36)
                                        Text("\(index + 1)")
                                            .font(.headline)
                                            .fontWeight(.black)
                                            .foregroundColor(.white)
                                    }

                                    // Name
                                    Text(entry.name)
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .lineLimit(1)

                                    Spacer()

                                    // Score
                                    Text("\(entry.score)")
                                        .font(.title2)
                                        .fontWeight(.black)
                                        .foregroundColor(.yellow)

                                    // Date
                                    Text(entry.formattedDate)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .frame(width: 60)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.08))
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }

                // Back button
                Button(action: { gameState.goToStart() }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back")
                            .fontWeight(.bold)
                    }
                    .font(.title3)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(Color.blue)
                    )
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            scores = ScoreManager.shared.getScores()
        }
    }

    private func rankColor(_ index: Int) -> Color {
        switch index {
        case 0: return .yellow
        case 1: return Color(white: 0.7)
        case 2: return Color(red: 0.8, green: 0.5, blue: 0.2)
        default: return Color(white: 0.3)
        }
    }
}
