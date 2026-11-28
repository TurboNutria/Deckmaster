import Foundation

/// Turns the many spellings of a card name into one comparable form.
///
/// PTCGL lists and TCGdex disagree on punctuation and symbols
/// ("Dedenne-GX" / "Dedenne GX", "Ditto Prism Star" / "Ditto ◇",
/// "Psychic Energy" / "Basic {P} Energy", "Unit Energy GRW" /
/// "Unit Energy GrassFireWater"). The result is lowercase,
/// without diacritics, and is only meant for comparing, never for display.
nonisolated enum NameNormalizer {
    static func normalize(_ name: String) -> String {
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
        // Expanded to TCGdex's spelling, so names and keys already stored stay valid.
        if let unitEnergy = text.wholeMatch(of: /unit energy ([a-z]{3})/), let types = typeNames(abbreviated: String(unitEnergy.1)) {
            text = "unit energy \(types)"
        }
        return text
    }

    /// "grw" → "grassfirewater". Nil when a letter isn't a type.
    private static func typeNames(abbreviated letters: String) -> String? {
        var names = ""
        for letter in letters {
            guard let type = energyTypes.first(where: { $0.symbol.lowercased() == String(letter) }) else { return nil }
            names += type.name.lowercased()
        }
        return names
    }

    /// The letters PTCGL uses for each type, written in braces: "Basic {P} Energy".
    private static let energyTypes: [(symbol: String, name: String)] = [
        ("G", "Grass"), ("R", "Fire"), ("W", "Water"), ("L", "Lightning"),
        ("P", "Psychic"), ("F", "Fighting"), ("D", "Darkness"), ("M", "Metal"),
        ("Y", "Fairy"), ("N", "Dragon"), ("C", "Colorless"),
    ]

    private static let symbolReplacements: [(String, String)] = [
        ("’", "'"), ("‘", "'"), ("ʼ", "'"),
        ("◇", " Prism Star"),
        ("☆", " Star"), ("★", " Star"),
        ("δ", " Delta"),
    ] + energyTypes.map { ("{\($0.symbol)}", $0.name) }
}
