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

    /// The series listing names a set's logo and symbol too, so art TCGdex adds
    /// after a set was indexed arrives without fetching the set again. A brief
    /// that leaves one out keeps what's stored.
    nonisolated func updateArt(from brief: TCGdexSetBrief) {
        if let logo = brief.logo, logo != logoURL { logoURL = logo }
        if let symbol = brief.symbol, symbol != symbolURL { symbolURL = symbol }
    }
}
