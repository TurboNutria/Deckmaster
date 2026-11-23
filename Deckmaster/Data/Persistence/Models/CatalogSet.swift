import Foundation
import SwiftData
import DeckmasterDomain

extension SchemaV1 {
    @Model nonisolated final class CatalogSet {
        #Index<CatalogSet>([\.setID], [\.ptcglCode])

        var setID: String = ""
        var name: String = ""
        var logoURL: URL?
        var symbolURL: URL?
        var releaseDate: Date?
        /// The code used in PTCGL decklists ("PAL", "TWM"). Some old sets have none.
        var ptcglCode: String?
        var isStandardLegal: Bool = false
        var isExpandedLegal: Bool = false
        /// Cards in the printed numbering (the "193" in "185/193").
        var officialCardCount: Int = 0
        /// Including secret rares above the printed numbering.
        var totalCardCount: Int = 0
        /// True once every card of the set is in the index.
        var isIndexed: Bool = false

        var series: CatalogSeries?

        init(setID: String, name: String) {
            self.setID = setID
            self.name = name
        }

        func isLegal(in format: GameFormat) -> Bool {
            switch format {
            case .standard: isStandardLegal
            case .expanded: isExpandedLegal
            }
        }
    }
}
