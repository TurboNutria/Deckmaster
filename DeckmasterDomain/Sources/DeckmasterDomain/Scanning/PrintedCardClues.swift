import Foundation

/// What the camera read from a card, reduced to what identifies it.
///
/// Modern cards print a strip at the bottom: regulation mark, set code with
/// language and number over the official count ("J DLR EN 003/103").
/// Older cards only print the number ("185/193"), so the name helps.
public struct PrintedCardClues: Equatable, Sendable {
    public var setCode: String?
    public var number: CardNumber?
    public var officialCount: Int?
    public var regulationMark: String?
    /// Every line, normalized like card names, to look for the name in.
    public var normalizedLines: [String]

    public init(setCode: String? = nil, number: CardNumber? = nil, officialCount: Int? = nil, regulationMark: String? = nil, normalizedLines: [String] = []) {
        self.setCode = setCode
        self.number = number
        self.officialCount = officialCount
        self.regulationMark = regulationMark
        self.normalizedLines = normalizedLines
    }

    public var isEmpty: Bool {
        setCode == nil && number == nil && normalizedLines.isEmpty
    }

    public static func parse(_ lines: [String]) -> PrintedCardClues {
        var clues = PrintedCardClues(normalizedLines: lines.map(NameNormalizer.normalize).filter { !$0.isEmpty })
        for line in lines {
            let text = line.uppercased()
            if clues.number == nil, let match = text.firstMatch(of: numberPattern) {
                clues.number = CardNumber(fixingDigits(String(match.1)))
                clues.officialCount = Int(fixingDigits(String(match.2)).filter(\.isNumber))
            }
            if clues.setCode == nil, let match = text.firstMatch(of: codePattern) {
                clues.setCode = String(match.2)
                if let mark = match.1 { clues.regulationMark = String(mark) }
            }
        }
        return clues
    }

    /// "003/103", "TG01/TG30", "185 / 193"; OCR may read zeros as O.
    nonisolated(unsafe) private static let numberPattern = /\b([A-Z]{0,4}[0-9O]{1,3}[A-Z]?)\s*\/\s*([A-Z]{0,4}[0-9O]{1,3})\b/

    /// "J DLR EN" or "DLREN": an optional regulation mark, the code, then the language.
    nonisolated(unsafe) private static let codePattern = /(?:\b([D-Z])\s+)?\b([A-Z][A-Z0-9]{1,3})\s?EN\b/

    private static func fixingDigits(_ token: String) -> String {
        // Only the digit run is fixed, so prefixes like "TG" keep their letters.
        guard let range = token.firstRange(of: /[0-9O]+/) else { return token }
        return token.replacingCharacters(in: range, with: token[range].replacing("O", with: "0"))
    }
}
