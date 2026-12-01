import Foundation
import SwiftData

extension SchemaV6 {
    /// A grouping of the trainer's cards, with a name and a cover of up to four cards.
    @Model nonisolated final class Binder {
        #Index<Binder>([\.uuid], [\.sortOrder])

        /// Stable across devices, for navigation and backups.
        var uuid: UUID = UUID()
        var name: String = ""
        /// Up to four card ids in cover order. Empty uses the first cards.
        var coverCardIDs: [String] = []
        /// Orders the sidebar and the collection page; lowest first.
        var sortOrder: Int = 0
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now

        @Relationship(deleteRule: .cascade, inverse: \BinderCard.binder)
        var cards: [BinderCard]? = []

        init(name: String, sortOrder: Int) {
            self.name = name
            self.sortOrder = sortOrder
        }

        /// In binder order; SwiftData doesn't keep the order of a relationship.
        var orderedCards: [BinderCard] {
            (cards ?? []).sorted { ($0.position, $0.addedAt) < ($1.position, $1.addedAt) }
        }
    }
}
