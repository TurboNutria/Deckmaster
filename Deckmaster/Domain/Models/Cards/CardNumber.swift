import Foundation

/// A collector number as printed or listed: "001", "SM217", "TG01", "55a", "FOUR".
///
/// Two numbers are equal when their `key` is equal, so "001" equals "1" and
/// "TG01" equals "TG1". `prefix` and `value` let a resolver fall back to the
/// numeric part when one side omits the prefix (PTCGL lists "SMP 217",
/// TCGdex stores "SM217").
nonisolated struct CardNumber: Hashable, Sendable, CustomStringConvertible {
    let prefix: String
    let value: Int?
    let suffix: String
    let key: String

    init(_ raw: String) {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if let match = text.wholeMatch(of: /([A-Z]*)([0-9]+)(.*)/) {
            let digits = match.2.drop { $0 == "0" }
            let number = digits.isEmpty ? "0" : String(digits)
            prefix = String(match.1)
            value = Int(number)
            suffix = String(match.3)
            key = prefix + number + suffix
        } else {
            prefix = text
            value = nil
            suffix = ""
            key = text
        }
    }

    var description: String { key }

    static func == (lhs: CardNumber, rhs: CardNumber) -> Bool { lhs.key == rhs.key }
    func hash(into hasher: inout Hasher) { hasher.combine(key) }
}
