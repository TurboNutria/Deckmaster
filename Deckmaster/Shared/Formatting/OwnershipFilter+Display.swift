import Foundation

extension OwnershipFilter {
    var title: LocalizedStringResource {
        switch self {
        case .all: .ownershipFilterAllOption
        case .owned: .ownershipFilterOwnedOption
        case .missing: .ownershipFilterMissingOption
        }
    }
}
