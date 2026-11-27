/// The All / Owned / Missing control of set detail and search.
nonisolated enum OwnershipFilter: String, CaseIterable, Identifiable, Sendable {
    case all, owned, missing

    var id: Self { self }

    func includes(quantity: Int) -> Bool {
        switch self {
        case .all: true
        case .owned: quantity > 0
        case .missing: quantity == 0
        }
    }
}
