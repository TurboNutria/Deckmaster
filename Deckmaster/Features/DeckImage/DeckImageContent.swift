import Foundation

/// What the shared image shows, taken from the deck page so both agree.
struct DeckImageContent: Equatable {
    struct Card: Identifiable, Equatable {
        let id: String
        let name: String
        let count: Int
        let imageBaseURL: URL?
    }

    struct Section: Identifiable, Equatable {
        let category: CardCategory?
        let cards: [Card]

        var id: String {
            category?.rawValue ?? ""
        }

        var cardCount: Int {
            cards.reduce(0) { $0 + $1.count }
        }
    }

    let name: String
    let format: GameFormat
    let archetypeName: String?
    let cardCount: Int
    let record: WinLossRecord
    let hue: CardHue
    let heroImageBaseURL: URL?
    let sections: [Section]

    init(
        name: String,
        format: GameFormat,
        archetypeName: String?,
        record: WinLossRecord,
        hue: CardHue,
        heroImageBaseURL: URL?,
        sections: [DeckDetailViewData.Section]
    ) {
        self.name = name
        self.format = format
        self.archetypeName = archetypeName
        self.record = record
        self.hue = hue
        self.heroImageBaseURL = heroImageBaseURL
        self.sections = sections.map { section in
            Section(category: section.category, cards: section.cells.map {
                Card(id: $0.id, name: $0.name, count: $0.count, imageBaseURL: $0.imageBaseURL)
            })
        }
        cardCount = self.sections.reduce(0) { $0 + $1.cardCount }
    }

    /// The hero first, so the header shows as soon as possible; no repeats.
    var imageBaseURLs: [URL] {
        var seen: Set<URL> = []
        return ([heroImageBaseURL] + sections.flatMap { $0.cards.map(\.imageBaseURL) })
            .compactMap(\.self)
            .filter { seen.insert($0).inserted }
    }
}
