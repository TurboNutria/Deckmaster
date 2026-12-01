import Foundation
import SwiftData

extension SchemaV6 {
    /// One printing in a binder: a slot, not a count of copies.
    ///
    /// Name and set are copied from the catalog so the binder draws without
    /// it. iCloud can bring the same card twice; show it once.
    @Model nonisolated final class BinderCard {
        #Index<BinderCard>([\.cardID])

        var cardID: String = ""
        var name: String = ""
        var setID: String = ""
        var position: Int = 0
        var addedAt: Date = Date.now
        var binder: Binder?

        init(cardID: String, name: String, setID: String, position: Int) {
            self.cardID = cardID
            self.name = name
            self.setID = setID
            self.position = position
        }
    }
}
