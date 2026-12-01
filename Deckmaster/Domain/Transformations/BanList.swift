/// Cards banned from play, from the official Play! Pokémon banned card list
/// (pokemon.com, read 1 December 2026). Standard and Unlimited ban nothing.
///
/// TCGdex marks most banned cards as not legal already, but not all of them
/// (Dark Explorers Sableye and the 75a Hex Maniac stay "legal" there), so the
/// list is checked on top. Trainers are banned by name, whatever the printing.
/// Pokémon are banned by the printings the list names: other cards with the
/// same name play differently and stay legal. Update it with each new list.
nonisolated enum BanList {
    private static let expandedTrainers: Set<String> = Set([
        "Chip-Chip Ice Axe", "Delinquent", "Forest of Giant Plants", "Ghetsis", "Hex Maniac",
        "Island Challenge Amulet", "Jessie & James", "Lt. Surge's Strategy", "Lysandre's Trump Card",
        "Maxie's Hidden Ball Trick", "Puzzle of Time", "Red Card", "Reset Stamp", "Scoop Up Net",
    ].map(NameNormalizer.normalize))

    /// TCGdex set id → collector numbers.
    private static let expandedPokemon: [String: Set<String>] = [
        "bw3": ["67"], // Archeops
        "bw5": ["110", "62"], // Archeops, Sableye
        "sm12": ["83"], // Duskull
        "sm6": ["83"], // Flabébé
        "swsh2": ["22"], // Flapple
        "swsh4.5sv": ["SV13"], // Flapple
        "swsh10tg": ["TG2"], // Flapple
        "swshp": ["SWSH22"], // Flapple
        "sm3.5": ["45"], // Marshadow
        "smp": ["SM85"], // Marshadow
        "swsh7": ["83", "185", "186"], // Medicham V
        "xy2": ["23"], // Milotic
        "sm10": ["78"], // Mismagius
        "sm5": ["114"], // Oranguru
        "xy6": ["77", "77A", "106"], // Shaymin-EX
        "sm8": ["90", "91"], // Unown
    ]

    /// `category` nil (details not downloaded yet) still checks Trainer names:
    /// no Pokémon shares one.
    static func isBanned(name: String, category: CardCategory?, setID: String, number: String, in format: GameFormat) -> Bool {
        guard format == .expanded else { return false }
        if category != .pokemon, expandedTrainers.contains(NameNormalizer.normalize(name)) {
            return true
        }
        guard category != .trainer, let numbers = expandedPokemon[setID] else { return false }
        return numbers.contains(CardNumber(number).key)
    }
}
