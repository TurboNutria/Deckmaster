import Foundation
import SwiftData

/// A card the user owns, tracked per printing variant.
///
/// Ownership is per `(cardID, variant)` because owning a reverse holo is not the
/// same as owning the normal print — the collection screen counts them separately.
@Model
final class CollectedCard {
    #Index<CollectedCard>([\.cardID], [\.cardID, \.variantRaw], [\.isFeatured])

    /// TCGdex card id, e.g. `sv08-004`.
    var cardID: String = ""

    /// Raw value of ``CardVariant``. Stored as a string so the schema survives
    /// TCGdex adding variant types we do not know about yet.
    var variantRaw: String = CardVariant.normal.rawValue

    var quantity: Int = 0

    /// Manually pinned to the "cartas destacadas" row on the collection screen.
    var isFeatured: Bool = false

    var acquiredAt: Date = Date.now

    var variant: CardVariant {
        get { CardVariant(rawValue: variantRaw) ?? .normal }
        set { variantRaw = newValue.rawValue }
    }

    init(
        cardID: String,
        variant: CardVariant = .normal,
        quantity: Int = 1,
        isFeatured: Bool = false,
        acquiredAt: Date = .now
    ) {
        self.cardID = cardID
        self.variantRaw = variant.rawValue
        self.quantity = quantity
        self.isFeatured = isFeatured
        self.acquiredAt = acquiredAt
    }
}

/// The printing variants TCGdex reports under a card's `variants` object.
enum CardVariant: String, Codable, CaseIterable, Sendable {
    case normal
    case holo
    case reverse
    case firstEdition
    case wPromo

    var displayName: String {
        switch self {
        case .normal: "Normal"
        case .holo: "Holo"
        case .reverse: "Reverse"
        case .firstEdition: "1st Edition"
        case .wPromo: "Promo"
        }
    }
}
