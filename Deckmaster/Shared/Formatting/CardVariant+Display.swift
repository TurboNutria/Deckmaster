import Foundation

extension CardVariant {
    var displayName: LocalizedStringResource {
        switch self {
        case .normal: .cardVariantNormalLabel
        case .holo: .cardVariantHoloLabel
        case .reverse: .cardVariantReverseLabel
        case .firstEdition: .cardVariantFirstEditionLabel
        case .promo: .cardVariantPromoLabel
        }
    }
}
