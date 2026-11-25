import Foundation

/// Turns the many spellings of a card name into one comparable form.
///
/// PTCGL lists and TCGdex disagree on punctuation and symbols
/// ("Dedenne-GX" / "Dedenne GX", "Ditto Prism Star" / "Ditto ◇",
/// "Psychic Energy" / "Basic Psychic Energy"). The result is lowercase,
/// without diacritics, and is only meant for comparing, never for display.
public enum NameNormalizer {
    public static func normalize(_ name: String) -> String {
        var text = name
        for (symbol, replacement) in symbolReplacements {
            text = text.replacing(symbol, with: replacement)
        }
        // Pokémon-EX (2012–2016) and Pokémon ex (2023–) are different names,
        // so the old uppercase suffix is kept distinct before lowercasing.
        text = text.replacing(/[\s-]EX\b/, with: "-EX")
        text = text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
        text = text.replacing(/-gx\b/, with: " gx")
        text = text.replacing(/\s+/, with: " ").trimmingCharacters(in: .whitespaces)
        if let basicEnergy = text.wholeMatch(of: /basic (\w+) energy/) {
            text = "\(basicEnergy.1) energy"
        }
        return text
    }

    private static let symbolReplacements: [(String, String)] = [
        ("’", "'"), ("‘", "'"), ("ʼ", "'"),
        ("◇", " Prism Star"),
        ("☆", " Star"), ("★", " Star"),
        ("δ", " Delta"),
    ]
}
