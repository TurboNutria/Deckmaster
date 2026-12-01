import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataProfileRepositoryTests {
    private let context: ModelContext
    private let repository: SwiftDataProfileRepository

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        repository = SwiftDataProfileRepository(context: context)
    }

    @Test func createsTheProfile() throws {
        try repository.saveProfile(name: "Aura", avatar: .photo(Data([1, 2, 3])))

        let profiles = try context.fetch(FetchDescriptor<TrainerProfile>())
        #expect(profiles.map(\.name) == ["Aura"])
        #expect(profiles.first?.avatarPhoto == Data([1, 2, 3]))
    }

    @Test func theAvatarIsAPhotoOrACardNeverBoth() throws {
        try repository.saveProfile(name: "Aura", avatar: .photo(Data([1])))
        try repository.saveProfile(name: "Aura", avatar: .card(id: "sv02-185"))

        let profile = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(profile.avatarPhoto == nil)
        #expect(profile.avatar == .card(id: "sv02-185"))
    }

    @Test func updatesTheOldestAndRemovesDuplicates() throws {
        let oldest = TrainerProfile(name: "First")
        oldest.createdAt = .distantPast
        context.insert(oldest)
        context.insert(TrainerProfile(name: "From another device"))
        try context.save()

        try repository.saveProfile(name: "Aura", avatar: .none)

        let profiles = try context.fetch(FetchDescriptor<TrainerProfile>())
        #expect(profiles.count == 1)
        #expect(profiles.first?.persistentModelID == oldest.persistentModelID)
        #expect(profiles.first?.name == "Aura")
    }

    @Test func creatingIfMissingNeverOverwritesAnExistingProfile() throws {
        try repository.createProfileIfMissing(name: "Aura", avatar: .card(id: "sv02-185"))
        try repository.createProfileIfMissing(name: "Someone else", avatar: .none)

        let profiles = try context.fetch(FetchDescriptor<TrainerProfile>())
        #expect(profiles.map(\.name) == ["Aura"])
        #expect(profiles.first?.avatar == .card(id: "sv02-185"))
    }
}
