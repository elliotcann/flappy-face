import UIKit

class HighScoresViewController: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var scores: [ScoreEntry] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "High Scores"
        view.backgroundColor = UIColor(red: 0.49, green: 0.78, blue: 0.97, alpha: 1)
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Done", style: .done, target: self, action: #selector(dismiss(_:)))

        setupTable()
        scores = ScoreManager.shared.allScores()
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(ScoreCell.self, forCellReuseIdentifier: "cell")
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func dismiss(_ sender: Any) {
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension HighScoresViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int { 1 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return scores.isEmpty ? 1 : scores.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return "Top Scores"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if scores.isEmpty {
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.textLabel?.text = "No scores yet – start playing!"
            cell.textLabel?.textAlignment = .center
            cell.textLabel?.textColor = .secondaryLabel
            return cell
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! ScoreCell
        let entry = scores[indexPath.row]
        cell.configure(rank: indexPath.row + 1, entry: entry)
        return cell
    }
}

// MARK: - ScoreCell
private class ScoreCell: UITableViewCell {
    private let rankLabel  = UILabel()
    private let scoreLabel = UILabel()
    private let dateLabel  = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none

        rankLabel.font = UIFont.boldSystemFont(ofSize: 20)
        rankLabel.textColor = UIColor(red: 0.85, green: 0.55, blue: 0.1, alpha: 1)
        rankLabel.setContentHuggingPriority(.required, for: .horizontal)

        scoreLabel.font = UIFont.boldSystemFont(ofSize: 24)
        scoreLabel.textColor = UIColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1)

        dateLabel.font = UIFont.systemFont(ofSize: 13)
        dateLabel.textColor = .secondaryLabel
        dateLabel.textAlignment = .right

        let stack = UIStackView(arrangedSubviews: [rankLabel, scoreLabel, dateLabel])
        stack.spacing = 12
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(rank: Int, entry: ScoreEntry) {
        let medals = ["🥇", "🥈", "🥉"]
        rankLabel.text = rank <= 3 ? medals[rank - 1] : "#\(rank)"

        let scoreText = "\(entry.score) pipe\(entry.score == 1 ? "" : "s")"
        scoreLabel.text = scoreText

        let fmt = DateFormatter()
        fmt.dateStyle = .short
        fmt.timeStyle = .short
        dateLabel.text = fmt.string(from: entry.date)
    }
}
