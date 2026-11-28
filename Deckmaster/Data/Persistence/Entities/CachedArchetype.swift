import Foundation
import SwiftData

extension SchemaV3 {
    /// An archetype seen in recent Limitless standings. Lives in the local
    /// catalog store: it can always be fetched again.
    @Model nonisolated final class CachedArchetype {
        #Index<CachedArchetype>([\.archetypeID])

        /// The Limitless deck id ("dragapult-ex"). Custom ids start with
        /// "custom-", so the two never clash.
        var archetypeID: String = ""
        var name: String = ""
        /// Pokémon names ("dragapult"), not image URLs.
        var icons: [String] = []
        /// Players on it in the standings read, to sort the picker.
        var playerCount: Int = 0
        var updatedAt: Date = Date.now

        init(archetypeID: String, name: String) {
            self.archetypeID = archetypeID
            self.name = name
        }
    }
}
