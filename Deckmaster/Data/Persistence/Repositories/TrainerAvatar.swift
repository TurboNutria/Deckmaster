import Foundation

/// What the trainer shows as avatar: a photo, a card from the catalog, or nothing.
nonisolated enum TrainerAvatar: Equatable, Sendable {
    case none
    case photo(Data)
    case card(id: String)

    var photo: Data? {
        if case .photo(let data) = self { data } else { nil }
    }

    var cardID: String? {
        if case .card(let id) = self { id } else { nil }
    }
}

extension TrainerProfile {
    /// The photo wins if both fields were ever set, which saving prevents.
    var avatar: TrainerAvatar {
        if let avatarPhoto { .photo(avatarPhoto) } else if let avatarCardID { .card(id: avatarCardID) } else { .none }
    }
}
