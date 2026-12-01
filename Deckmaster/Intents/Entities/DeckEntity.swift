import AppIntents
import CoreSpotlight
import Foundation

/// A deck for Siri, Shortcuts and Spotlight. Its id is the deck's `uuid`,
/// which iCloud syncs, so a shortcut made on one device works on the others.
struct DeckEntity: IndexedEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Deck")
    static let defaultQuery = DeckEntityQuery()

    let id: UUID

    @Property(title: "Name", indexingKey: \.title)
    var name: String

    @Property(title: "Record")
    var record: String

    /// "Standard · Dragapult", for the subtitle and Spotlight.
    let detail: String

    init(_ deck: DeckSnapshot) {
        id = deck.id
        detail = [String(localized: deck.format.title), deck.archetypeName].compactMap(\.self).joined(separator: TextSeparator.middleDot)
        name = deck.name
        record = deck.record.recordText
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(detail)")
    }

    var attributeSet: CSSearchableItemAttributeSet {
        let attributes = CSSearchableItemAttributeSet()
        attributes.contentDescription = [detail, record].joined(separator: TextSeparator.middleDot)
        return attributes
    }
}
