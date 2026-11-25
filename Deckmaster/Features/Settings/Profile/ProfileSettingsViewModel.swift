import Foundation
import Observation

/// Edits the profile in place: every change is saved as it happens, as in Settings.
@Observable
final class ProfileSettingsViewModel {
    var name: String
    private(set) var avatar: TrainerAvatar
    private(set) var isProcessingPhoto = false
    private(set) var saveError: LocalizedStringResource?

    private let profiles: any ProfileRepository
    private var savedName: String

    init(profiles: any ProfileRepository, name: String, avatar: TrainerAvatar) {
        self.profiles = profiles
        self.name = name
        self.savedName = name
        self.avatar = avatar
    }

    /// An empty name is not saved; the field goes back to the last one.
    func commitName() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            name = savedName
            return
        }
        name = trimmed
        guard trimmed != savedName else { return }
        if save(name: trimmed, avatar: avatar) {
            savedName = trimmed
        }
    }

    /// `nil` removes the avatar.
    func setPhoto(_ data: Data?) async {
        guard let data else {
            setAvatar(.none)
            return
        }
        isProcessingPhoto = true
        defer { isProcessingPhoto = false }
        guard let prepared = await AvatarPhoto.prepare(data) else {
            saveError = "That photo couldn’t be used. Try another one."
            return
        }
        setAvatar(.photo(prepared))
    }

    func chooseCard(id: String) {
        setAvatar(.card(id: id))
    }

    private func setAvatar(_ newAvatar: TrainerAvatar) {
        if save(name: savedName, avatar: newAvatar) {
            avatar = newAvatar
        }
    }

    private func save(name: String, avatar: TrainerAvatar) -> Bool {
        do {
            try profiles.saveProfile(name: name, avatar: avatar)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
