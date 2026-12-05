import SwiftUI

extension View {
    /// Stops a page from scrolling or bouncing under its empty-state overlay,
    /// where there's nothing to scroll to. Only the vertical axis is locked, so
    /// filter chips above the empty state still scroll sideways.
    func scrollLocked(when isEmpty: Bool) -> some View {
        scrollBounceBehavior(isEmpty ? .basedOnSize : .automatic, axes: .vertical)
    }
}
