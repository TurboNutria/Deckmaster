import Foundation
import SwiftData
import DeckmasterDomain

extension SchemaV1 {
    /// Copies of one printing and variant in the collection.
    ///
    /// Name, set and functional key are copied from the catalog so the
    /// collection and missing-card checks work without it. iCloud can create
    /// duplicate rows for the same card and variant; always aggregate.
    @Model nonisolated final class OwnedCard {
        #Index<OwnedCard>([\.cardID], [\.functionalKey], [\.isFeatured], [\.setID])

        var cardID: String = ""
        var variantRaw: String = CardVariant.normal.rawValue
        var quantity: Int = 0
        var isFeatured: Bool = false
        var setID: String = ""
        var name: String = ""
        /// Nil when the card was added before its details were downloaded.
        var functionalKey: String?
        var addedAt: Date = Date.now

        init(cardID: String, variant: CardVariant, quantity: Int) {
            self.cardID = cardID
            self.variantRaw = variant.rawValue
            self.quantity = quantity
        }

        var variant: CardVariant {
            get { CardVariant(rawValue: variantRaw) ?? .normal }
            set { variantRaw = newValue.rawValue }
        }
    }
}
