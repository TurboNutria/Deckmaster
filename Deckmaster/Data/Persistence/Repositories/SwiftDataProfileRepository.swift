import Foundation
import SwiftData

final class SwiftDataProfileRepository: ProfileRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func saveProfile(name: String, avatar: TrainerAvatar) throws {
        let profiles = try context.fetch(FetchDescriptor<TrainerProfile>(sortBy: [SortDescriptor(\.createdAt)]))
        let profile = profiles.first ?? TrainerProfile(name: name)
        if profiles.isEmpty {
            context.insert(profile)
        }
        for duplicate in profiles.dropFirst() {
            context.delete(duplicate)
        }
        profile.name = name
        profile.avatarPhoto = avatar.photo
        profile.avatarCardID = avatar.cardID
        try context.save()
    }
}
