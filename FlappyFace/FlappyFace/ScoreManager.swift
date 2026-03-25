import Foundation

struct ScoreEntry: Codable {
    let score: Int
    let date: Date
}

class ScoreManager {
    static let shared = ScoreManager()
    private let key = "highScores"
    private let maxEntries = 10

    private init() {}

    func allScores() -> [ScoreEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let scores = try? JSONDecoder().decode([ScoreEntry].self, from: data) else {
            return []
        }
        return scores.sorted { $0.score > $1.score }
    }

    func highScore() -> Int {
        return allScores().first?.score ?? 0
    }

    func save(score: Int) {
        var scores = allScores()
        scores.append(ScoreEntry(score: score, date: Date()))
        scores.sort { $0.score > $1.score }
        if scores.count > maxEntries { scores = Array(scores.prefix(maxEntries)) }
        if let data = try? JSONEncoder().encode(scores) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
