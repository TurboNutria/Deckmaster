import CoreGraphics
import Foundation

/// The paper proxies are printed on, in PDF points (1/72 in).
nonisolated enum PaperSize: String, CaseIterable, Sendable {
    case a4
    case letter

    private enum Constants {
        static let a4 = CGSize(width: 595.28, height: 841.89)
        static let letter = CGSize(width: 612, height: 792)
    }

    var size: CGSize {
        switch self {
        case .a4: Constants.a4
        case .letter: Constants.letter
        }
    }

    /// Letter where the region measures in inches (the US and a few others), else A4.
    static func regionDefault(_ locale: Locale = .current) -> PaperSize {
        locale.measurementSystem == .us ? .letter : .a4
    }
}
