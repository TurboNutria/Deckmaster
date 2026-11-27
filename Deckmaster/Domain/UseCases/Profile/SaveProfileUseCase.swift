struct SaveProfileUseCase {
    private let profiles: any ProfileRepository

    init(profiles: any ProfileRepository) {
        self.profiles = profiles
    }

    func execute(name: String, avatar: TrainerAvatar) throws {
        try profiles.saveProfile(name: name, avatar: avatar)
    }
}
