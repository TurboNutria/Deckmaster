/// Onboarding's save: it never overwrites a profile the trainer didn't see.
struct CreateProfileIfMissingUseCase {
    private let profiles: any ProfileRepository

    init(profiles: any ProfileRepository) {
        self.profiles = profiles
    }

    func execute(name: String, avatar: TrainerAvatar) throws {
        try profiles.createProfileIfMissing(name: name, avatar: avatar)
    }
}
