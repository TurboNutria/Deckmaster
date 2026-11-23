import Foundation
import SwiftData

extension SchemaV1 {
    /// An era of sets, such as Scarlet & Violet.
    @Model nonisolated final class CatalogSeries {
        #Index<CatalogSeries>([\.seriesID])

        var seriesID: String = ""
        var name: String = ""
        var logoURL: URL?
        var releaseDate: Date?

        @Relationship(deleteRule: .cascade, inverse: \CatalogSet.series)
        var sets: [CatalogSet]? = []

        init(seriesID: String, name: String) {
            self.seriesID = seriesID
            self.name = name
        }
    }
}
