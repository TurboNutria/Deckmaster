import Testing
@testable import DeckmasterDomain

struct CardCategoryTests {
    @Test func rawValuesAreStable() {
        #expect(CardCategory.allCases.map(\.rawValue) == ["pokemon", "trainer", "energy"])
    }
}
