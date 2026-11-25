import Foundation

/// The All / Owned / Missing control of set detail and search.
enum OwnershipFilter: String, CaseIterable, Identifiable {
    case all, owned, missing

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .all: "All"
        case .owned: "Owned"
        case .missing: "Missing"
        }
    }

    func includes(quantity: Int) -> Bool {
        switch self {
        case .all: true
        case .owned: quantity > 0
        case .missing: quantity == 0
        }
    }
}
