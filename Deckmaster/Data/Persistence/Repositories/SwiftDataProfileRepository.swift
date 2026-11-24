import Foundation
import SwiftData

final class SwiftDataProfileRepository: ProfileRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func saveProfile(name: String, photo: Data?) throws {
        let profiles = try context.fetch(FetchDescriptor<TrainerProfile>(sortBy: [SortDescriptor(\.createdAt)]))
        let profile = profiles.first ?? TrainerProfile(name: name)
        if profiles.isEmpty {
            context.insert(profile)
        }
        for duplicate in profiles.dropFirst() {
            context.delete(duplicate)
        }
        profile.name = name
        profile.avatarPhoto = photo
        try context.save()
    }
}
