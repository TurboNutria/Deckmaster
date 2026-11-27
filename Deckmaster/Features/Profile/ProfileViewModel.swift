import Foundation
import Observation

/// Edits the profile in place: every change is saved as it happens, as in Settings.
@Observable
final class ProfileViewModel {
    var name: String
    private(set) var avatar: TrainerAvatar
    private(set) var isProcessingPhoto = false
    private(set) var saveError: LocalizedStringResource?

    private let saveProfile: SaveProfileUseCase
    private let prepareAvatarPhoto: PrepareAvatarPhotoUseCase
    private var savedName: String

    init(
        saveProfile: SaveProfileUseCase,
        prepareAvatarPhoto: PrepareAvatarPhotoUseCase = PrepareAvatarPhotoUseCase(),
        name: String,
        avatar: TrainerAvatar
    ) {
        self.saveProfile = saveProfile
        self.prepareAvatarPhoto = prepareAvatarPhoto
        self.name = name
        self.savedName = name
        self.avatar = avatar
    }

    convenience init(dependencies: AppDependencies, name: String, avatar: TrainerAvatar) {
        self.init(saveProfile: SaveProfileUseCase(profiles: dependencies.profiles), name: name, avatar: avatar)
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
        guard let prepared = await prepareAvatarPhoto.execute(data) else {
            saveError = .profilePhotoUnusableMessage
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
            try saveProfile.execute(name: name, avatar: avatar)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
