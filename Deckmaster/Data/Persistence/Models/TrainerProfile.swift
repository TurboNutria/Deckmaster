import Foundation
import SwiftData

extension SchemaV1 {
    /// There is one profile. If iCloud brings a second, the oldest one wins.
    @Model nonisolated final class TrainerProfile {
        var name: String = ""
        /// A card from the catalog used as avatar, or nil when a photo is used.
        var avatarCardID: String?
        @Attribute(.externalStorage) var avatarPhoto: Data?
        var createdAt: Date = Date.now

        init(name: String) {
            self.name = name
        }
    }
}
