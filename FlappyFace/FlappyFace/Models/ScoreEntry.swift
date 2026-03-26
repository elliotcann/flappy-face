import Foundation

struct ScoreEntry: Codable, Identifiable {
    let id: UUID
    let name: String
    let score: Int
    let date: Date

    init(name: String, score: Int) {
        self.id = UUID()
        self.name = name
        self.score = score
        self.date = Date()
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}
