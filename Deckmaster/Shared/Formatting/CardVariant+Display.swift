import DeckmasterDomain
import Foundation

extension CardVariant {
    var displayName: LocalizedStringResource {
        switch self {
        case .normal: "Normal"
        case .holo: "Holo"
        case .reverse: "Reverse Holo"
        case .firstEdition: "1st Edition"
        case .promo: "Promo"
        }
    }
}
