import Testing
@testable import DeckmasterDomain

/// These raw values are written to the database. Changing one orphans saved data.
struct PersistedRawValuesTests {
    @Test func cardCategory() {
        #expect(CardCategory.allCases.map(\.rawValue) == ["pokemon", "trainer", "energy"])
    }

    @Test func cardVariant() {
        #expect(CardVariant.allCases.map(\.rawValue) == ["normal", "holo", "reverse", "firstEdition", "promo"])
    }

    @Test func gameFormat() {
        #expect(GameFormat.allCases.map(\.rawValue) == ["standard", "expanded"])
    }
}
