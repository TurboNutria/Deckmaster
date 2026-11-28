import Foundation
import SwiftData

extension SchemaV2 {
    /// An archetype the trainer made, for decks and rivals Limitless doesn't name.
    @Model nonisolated final class CustomArchetype {
        #Index<CustomArchetype>([\.archetypeID])

        static let idPrefix = "custom-"

        /// "custom-<uuid>", so it never clashes with a Limitless id.
        var archetypeID: String = ""
        var name: String = ""
        /// A card whose art stands for the archetype.
        var iconCardID: String?
        var createdAt: Date = Date.now

        init(name: String) {
            self.archetypeID = Self.idPrefix + UUID().uuidString.lowercased()
            self.name = name
        }
    }
}
