import Foundation

/// What someone typed in the catalog search.
///
/// "DLR 11" or "pal 185" may be a set code and a number, as printed at the
/// bottom of a card. Whether the code exists is up to the caller, which knows
/// the catalog; when it does not, the text is searched as a name.
public struct CatalogSearchQuery: Equatable, Sendable {
    public let text: String
    public let normalizedText: String
    public let setCode: String?
    public let number: CardNumber?

    public init(_ text: String) {
        self.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        self.normalizedText = NameNormalizer.normalize(self.text)
        if let match = self.text.wholeMatch(of: /([A-Za-z][A-Za-z0-9]{1,4})\s+([A-Za-z]{0,4}[0-9]+[A-Za-z]?)/) {
            setCode = String(match.1).uppercased()
            number = CardNumber(String(match.2))
        } else {
            setCode = nil
            number = nil
        }
    }

    public var isEmpty: Bool {
        normalizedText.isEmpty
    }
}
