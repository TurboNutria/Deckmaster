extension CatalogCard {
    nonisolated var hue: CardHue {
        CardHue.resolve(category: category, types: types, trainerType: trainerType)
    }
}
