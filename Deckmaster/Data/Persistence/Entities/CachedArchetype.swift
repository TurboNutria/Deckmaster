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
        /// Players on it in the last standings read, per format, to sort the
        /// picker. Zero once it stops showing up; it stays for old matches' sake.
        var standardPlayerCount: Int = 0
        var expandedPlayerCount: Int = 0
        var updatedAt: Date = Date.now

        init(archetypeID: String, name: String) {
            self.archetypeID = archetypeID
            self.name = name
        }

        func playerCount(in format: GameFormat) -> Int {
            switch format {
            case .standard: standardPlayerCount
            case .expanded: expandedPlayerCount
            }
        }
    }
}
