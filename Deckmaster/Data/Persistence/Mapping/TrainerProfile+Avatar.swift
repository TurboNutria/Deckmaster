extension TrainerProfile {
    /// The photo wins if both fields were ever set, which saving prevents.
    var avatar: TrainerAvatar {
        if let avatarPhoto { .photo(avatarPhoto) } else if let avatarCardID { .card(id: avatarCardID) } else { .none }
    }
}
