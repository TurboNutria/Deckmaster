extension CatalogSeries {
    nonisolated func update(from dto: TCGdexSeries) {
        name = dto.name
        logoURL = dto.logo
        releaseDate = TCGdexDate.parse(dto.releaseDate)
    }
}
