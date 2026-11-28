import CoreGraphics
import Observation

/// Where the header ends on screen, written while scrolling. Only the backdrop
/// reads it, so scrolling redraws the backdrop and not the whole list.
@Observable
final class CardHeaderGeometry {
    var bottom: CGFloat?
}
