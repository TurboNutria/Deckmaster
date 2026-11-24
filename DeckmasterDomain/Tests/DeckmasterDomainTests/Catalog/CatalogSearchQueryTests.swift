import Testing
@testable import DeckmasterDomain

struct CatalogSearchQueryTests {
    @Test(arguments: [
        ("DLR 11", "DLR", "11"),
        ("pal 185", "PAL", "185"),
        ("  svp 044 ", "SVP", "44"),
        ("LOR TG01", "LOR", "TG1"),
        ("xy 98a", "XY", "98A"),
    ])
    func recognisesCodeAndNumber(text: String, code: String, numberKey: String) {
        let query = CatalogSearchQuery(text)
        #expect(query.setCode == code)
        #expect(query.number?.key == numberKey)
    }

    @Test(arguments: ["Iono", "Mega Golisopod ex", "Boss's Orders", "185"])
    func plainNamesHaveNoCode(text: String) {
        #expect(CatalogSearchQuery(text).setCode == nil)
    }

    @Test func normalizesTheTextForNameSearch() {
        #expect(CatalogSearchQuery(" Pokémon Catcher ").normalizedText == "pokemon catcher")
        #expect(CatalogSearchQuery("   ").isEmpty)
    }
}
