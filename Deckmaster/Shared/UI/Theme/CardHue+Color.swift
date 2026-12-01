import UIKit

extension CardHue {
    /// Close to the colours printed on the cards, softened to sit beside the slate theme.
    nonisolated var color: UIColor {
        switch self {
        case .grass: UIColor(hex: 0x5FA343)
        case .fire: UIColor(hex: 0xE4572E)
        case .water: UIColor(hex: 0x2F8FD8)
        case .lightning: UIColor(hex: 0xE8B923)
        case .psychic: UIColor(hex: 0x9B5BB5)
        case .fighting: UIColor(hex: 0xB5651D)
        case .darkness: UIColor(hex: 0x2F4F5A)
        case .metal: UIColor(hex: 0x8A9AA6)
        case .dragon: UIColor(hex: 0xB8952B)
        case .fairy: UIColor(hex: 0xE07AA8)
        case .colorless: UIColor(hex: 0xB8B4A8)
        case .item: UIColor(hex: 0x3C7DC4)
        case .supporter: UIColor(hex: 0xE0812F)
        case .stadium: UIColor(hex: 0x4E9E5C)
        case .tool: UIColor(hex: 0x8A5BB5)
        }
    }
}
