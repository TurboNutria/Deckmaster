import Foundation

/// Writes the trainer profile. Screens read it with `@Query`.
protocol ProfileRepository {
    /// Saves into the oldest profile and removes any others iCloud brought.
    func saveProfile(name: String, avatar: TrainerAvatar) throws
}
