import Foundation

nonisolated extension WinLossRecord {
    private enum Constants {
        static let dash = "–"
    }

    /// A match's games: "2–1", with ties only when there were any ("1–1–1").
    var scoreText: String {
        let parts = ties > 0 ? [wins, losses, ties] : [wins, losses]
        return parts.map(String.init).joined(separator: Constants.dash)
    }

    /// A deck's or tournament's record, always with ties: "7–3–0".
    var recordText: String {
        [wins, losses, ties].map(String.init).joined(separator: Constants.dash)
    }
}
