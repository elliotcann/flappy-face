import Foundation

class ScoreManager {
    static let shared = ScoreManager()
    private let key = "flappyFaceHighScores"
    private let maxScores = 10

    private init() {}

    func getScores() -> [ScoreEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let scores = try? JSONDecoder().decode([ScoreEntry].self, from: data) else {
            return []
        }
        return scores.sorted { $0.score > $1.score }
    }

    func addScore(name: String, score: Int) {
        var scores = getScores()
        let entry = ScoreEntry(name: name, score: score)
        scores.append(entry)
        scores.sort { $0.score > $1.score }
        if scores.count > maxScores {
            scores = Array(scores.prefix(maxScores))
        }
        if let data = try? JSONEncoder().encode(scores) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func isHighScore(_ score: Int) -> Bool {
        let scores = getScores()
        if scores.count < maxScores { return true }
        return score > (scores.last?.score ?? 0)
    }

    func clearScores() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
