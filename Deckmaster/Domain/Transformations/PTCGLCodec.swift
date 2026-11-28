import Foundation

/// Reads and writes decklists in the text format PTCGL exports, which
/// Limitless uses too:
///
///     Pokémon: 20
///     4 Dreepy TWM 128
///
///     Trainer: 31
///     …
///     Total Cards: 60
///
/// Reading also accepts the old PTCGO export ("##Pokémon - 12", "* 4 …")
/// and hand-written lists: "4x Iono", lines without set and number, extra
/// spaces, headers like "Pokémon (3)". Anything else is reported, not dropped.
nonisolated enum PTCGLCodec {
    private enum Constants {
        static let exportHeaders: [(CardCategory, String)] = [
            (.pokemon, "Pokémon"), (.trainer, "Trainer"), (.energy, "Energy"),
        ]
        static let exportTotalLabel = "Total Cards"
        /// Header labels start with one of these, compared lowercase and
        /// without accents. The Spanish ones come from lists typed by hand.
        static let sectionKeywords: [(String, CardCategory)] = [
            ("pokemon", .pokemon), ("trainer", .trainer), ("entrenador", .trainer),
            ("energy", .energy), ("energia", .energy),
        ]
        static let totalKeyword = "total"
        static let legacyBullet = "*"
        /// PTCGO wraps its export in lines of asterisks.
        static let decorationPrefix = "**"
        /// Old exports use this instead of a set code for basic energy.
        static let energySetCode = "Energy"
        /// A set code, a number, and at least one word of name.
        static let minimumTokensWithReference = 3
    }

    // MARK: Decoding

    static func decode(_ text: String) -> DecodedDeckList {
        var entries: [DeckListEntry] = []
        var unreadableLines: [DecodedDeckList.UnreadableLine] = []
        var section: CardCategory?
        var declaredTotal: Int?

        let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
        for (index, rawLine) in lines.enumerated() {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix(Constants.decorationPrefix) { continue }

            switch header(in: line) {
            case .section(let category):
                section = category
            case .total(let count):
                declaredTotal = count
            case nil:
                if let entry = entry(in: line, section: section) {
                    entries.append(entry)
                } else {
                    unreadableLines.append(.init(lineNumber: index + 1, text: line))
                }
            }
        }
        return DecodedDeckList(list: DeckList(entries: entries), unreadableLines: unreadableLines, declaredTotal: declaredTotal)
    }

    private enum Header {
        case section(CardCategory)
        case total(Int?)
    }

    /// "Pokémon: 20", "##Trainer Cards - 36", "Pokémon (3)", "Energy", "Total Cards: 60".
    private static func header(in line: String) -> Header? {
        guard let match = line.wholeMatch(of: headerPattern) else { return nil }
        let label = String(match.1).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        let count = (match.2 ?? match.3).flatMap { Int($0) }

        if label.hasPrefix(Constants.totalKeyword) {
            return .total(count)
        }
        let category = Constants.sectionKeywords.first { label.hasPrefix($0.0) }?.1
        return category.map(Header.section)
    }

    private static func entry(in line: String, section: CardCategory?) -> DeckListEntry? {
        var tokens = line.split(whereSeparator: \.isWhitespace).map(String.init)
        if tokens.first == Constants.legacyBullet { tokens.removeFirst() }

        guard let first = tokens.first,
              let match = first.wholeMatch(of: countPattern),
              let count = Int(match.1), count > 0
        else { return nil }
        tokens.removeFirst()
        guard !tokens.isEmpty else { return nil }

        var reference: PrintingReference?
        if tokens.count >= Constants.minimumTokensWithReference,
           let number = tokens.last, number.wholeMatch(of: numberPattern) != nil,
           isSetCode(tokens[tokens.count - 2]) {
            reference = PrintingReference(setCode: tokens[tokens.count - 2], number: number)
            tokens.removeLast(2)
        }
        return DeckListEntry(count: count, name: tokens.joined(separator: " "), reference: reference, section: section)
    }

    private static func isSetCode(_ token: String) -> Bool {
        token == Constants.energySetCode || token.wholeMatch(of: setCodePattern) != nil
    }

    // A label without digits or separators, then ": 20", "- 36" or "(3)", or nothing.
    nonisolated(unsafe) private static let headerPattern = /#*\s*([^\d:()\-–]+?)\s*(?:[:\-–]\s*(\d+)|\(\s*(\d+)\s*\))?/
    // "4" or "4x".
    nonisolated(unsafe) private static let countPattern = /(\d{1,2})[xX]?/
    // "TWM", "30C", "PR-SW", "SVE".
    nonisolated(unsafe) private static let setCodePattern = /[A-Z0-9][A-Z0-9-]{1,6}/
    // "128", "TG01", "SWSH167", "55a", "CC15".
    nonisolated(unsafe) private static let numberPattern = /[A-Za-z]{0,4}\d+[A-Za-z]?/

    // MARK: Encoding

    /// Writes the list the way PTCGL exports it, so PTCGL and Limitless
    /// can import it back. Empty sections are left out.
    static func encode(_ list: DeckList) -> String {
        var blocks: [String] = []
        for (category, label) in Constants.exportHeaders {
            let entries = list.entries(in: category)
            guard !entries.isEmpty else { continue }
            let count = entries.reduce(0) { $0 + $1.count }
            blocks.append((["\(label): \(count)"] + entries.map(line(for:))).joined(separator: "\n"))
        }
        let unsorted = list.entries(in: nil)
        if !unsorted.isEmpty {
            blocks.append(unsorted.map(line(for:)).joined(separator: "\n"))
        }
        blocks.append("\(Constants.exportTotalLabel): \(list.cardCount)")
        return blocks.joined(separator: "\n\n") + "\n"
    }

    private static func line(for entry: DeckListEntry) -> String {
        var parts = ["\(entry.count)", exportedName(entry.name)]
        if let reference = entry.reference {
            parts += [reference.setCode, exportedNumber(reference.number)]
        }
        return parts.joined(separator: " ")
    }

    /// TCGdex names some basic Energy "Basic Psychic Energy"; PTCGL lists write "Psychic Energy".
    private static func exportedName(_ name: String) -> String {
        guard let match = name.wholeMatch(of: /Basic (\w+) Energy/) else { return name }
        return "\(match.1) Energy"
    }

    /// TCGdex pads numbers ("001"); PTCGL lists don't. Prefixed numbers stay as they are.
    private static func exportedNumber(_ number: String) -> String {
        Int(number).map(String.init) ?? number
    }
}
