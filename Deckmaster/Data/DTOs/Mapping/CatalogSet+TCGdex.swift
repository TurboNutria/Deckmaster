extension CatalogSet {
    /// Sets that PTCGL lists with a code TCGdex does not have.
    nonisolated static let ptcglCodeAliases = ["swshp": "SP"]

    nonisolated func update(from dto: TCGdexSet) {
        name = dto.name
        logoURL = dto.logo
        symbolURL = dto.symbol
        releaseDate = TCGdexDate.parse(dto.releaseDate)
        ptcglCode = dto.abbreviation?.official ?? Self.ptcglCodeAliases[dto.id]
        isStandardLegal = dto.legal?.standard ?? false
        isExpandedLegal = dto.legal?.expanded ?? false
        officialCardCount = dto.cardCount.official
        totalCardCount = dto.cardCount.total
    }
}
