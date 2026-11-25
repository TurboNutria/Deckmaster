import SwiftUI

struct SearchSetRow: View {
    let set: CatalogSet

    var body: some View {
        LabeledContent {
            if let code = set.ptcglCode {
                Text(verbatim: code)
            }
        } label: {
            Text(set.name)
            if let date = set.releaseDate {
                Text(date, format: .dateTime.month(.abbreviated).year())
            }
        }
    }
}
