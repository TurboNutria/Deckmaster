import SwiftUI
import UIKit

/// App surfaces. Light mode keeps the system colors; dark mode swaps pure
/// black for a blue-grey slate.
extension ShapeStyle where Self == Color {
    /// Behind the sidebar list.
    static var themeSidebar: Color { .themed(light: .systemBackground, dark: Palette.sidebar) }
    /// Behind plain screens such as grids.
    static var themeBackground: Color { .themed(light: .systemBackground, dark: Palette.background) }
    /// Behind grouped lists, forms and tiled pages.
    static var themeGroupedBackground: Color { .themed(light: .systemGroupedBackground, dark: Palette.background) }
    /// Rows of grouped lists, and tiles.
    static var themeSurface: Color { .themed(light: .secondarySystemGroupedBackground, dark: Palette.surface) }
}

private enum Palette {
    static let sidebar = UIColor(hex: 0x232930)
    static let background = UIColor(hex: 0x1D2129)
    static let surface = UIColor(hex: 0x2C313A)
}

private extension Color {
    static func themed(light: UIColor, dark: UIColor) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }
}

private extension UIColor {
    private enum Constants {
        static let channelMax: CGFloat = 255
        static let redShift: UInt32 = 16
        static let greenShift: UInt32 = 8
        static let channelMask: UInt32 = 0xFF
    }

    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> Constants.redShift) & Constants.channelMask) / Constants.channelMax,
            green: CGFloat((hex >> Constants.greenShift) & Constants.channelMask) / Constants.channelMax,
            blue: CGFloat(hex & Constants.channelMask) / Constants.channelMax,
            alpha: 1
        )
    }
}
