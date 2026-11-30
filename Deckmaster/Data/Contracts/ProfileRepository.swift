import Foundation

/// Writes the trainer profile. Screens read it with `@Query`.
protocol ProfileRepository {
    /// Saves into the oldest profile and removes any others iCloud brought.
    func saveProfile(name: String, avatar: TrainerAvatar) throws
    /// Creates the profile only if there is none yet, so a profile another
    /// device synced is never overwritten by one typed before it arrived.
    func createProfileIfMissing(name: String, avatar: TrainerAvatar) throws
    /// Keeps the oldest profile and removes any others iCloud brought.
    func mergeDuplicates() throws
}
