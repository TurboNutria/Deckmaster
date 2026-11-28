import SwiftData
import SwiftUI

/// An archetype's current name, custom or from Limitless, looked up by id.
struct ArchetypeNameText: View {
    let fallback: String

    @Query private var custom: [CustomArchetype]
    @Query private var cached: [CachedArchetype]

    /// `fallback` shows when neither store knows the id, such as a copied match name.
    init(archetypeID: String, fallback: String) {
        self.fallback = fallback
        var customDescriptor = FetchDescriptor<CustomArchetype>(predicate: #Predicate { $0.archetypeID == archetypeID })
        customDescriptor.fetchLimit = 1
        _custom = Query(customDescriptor)
        var cachedDescriptor = FetchDescriptor<CachedArchetype>(predicate: #Predicate { $0.archetypeID == archetypeID })
        cachedDescriptor.fetchLimit = 1
        _cached = Query(cachedDescriptor)
    }

    var body: some View {
        Text(custom.first?.name ?? cached.first?.name ?? fallback)
    }
}
