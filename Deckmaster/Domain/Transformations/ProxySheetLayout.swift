import CoreGraphics
import Foundation

/// Where proxies go on the page: real size (63 × 88 mm), three by three,
/// edge to edge so one cut separates two cards, centred on the paper.
nonisolated struct ProxySheetLayout: Sendable {
    enum Constants {
        static let pointsPerMillimetre: CGFloat = 72 / 25.4
        static let cardWidthMillimetres: CGFloat = 63
        static let cardHeightMillimetres: CGFloat = 88
        static let columns = 3
        static let rows = 3
        /// How far each cut mark reaches into the margin.
        static let cutMarkLength: CGFloat = 12
        /// Gap between a cut mark and the cards, so it never prints on them.
        static let cutMarkGap: CGFloat = 3
    }

    nonisolated struct CutMark: Hashable, Sendable {
        let from: CGPoint
        let to: CGPoint
    }

    let paper: CGSize

    init(paper: PaperSize) {
        self.paper = paper.size
    }

    static var cardSize: CGSize {
        CGSize(
            width: Constants.cardWidthMillimetres * Constants.pointsPerMillimetre,
            height: Constants.cardHeightMillimetres * Constants.pointsPerMillimetre
        )
    }

    static var cardsPerPage: Int {
        Constants.columns * Constants.rows
    }

    /// The block of nine cards, centred.
    var grid: CGRect {
        let size = CGSize(
            width: Self.cardSize.width * CGFloat(Constants.columns),
            height: Self.cardSize.height * CGFloat(Constants.rows)
        )
        return CGRect(x: (paper.width - size.width) / 2, y: (paper.height - size.height) / 2, width: size.width, height: size.height)
    }

    /// The rect of the nth card on a page, row by row from the top left.
    func cardRect(at index: Int) -> CGRect {
        let column = index % Constants.columns
        let row = index / Constants.columns
        return CGRect(
            x: grid.minX + CGFloat(column) * Self.cardSize.width,
            y: grid.minY + CGFloat(row) * Self.cardSize.height,
            width: Self.cardSize.width,
            height: Self.cardSize.height
        )
    }

    /// Short lines in the margins along every cut, top and bottom for the
    /// columns, left and right for the rows. None touches a card.
    var cutMarks: [CutMark] {
        let grid = grid
        let length = Constants.cutMarkLength
        let gap = Constants.cutMarkGap
        let xs = (0...Constants.columns).map { grid.minX + CGFloat($0) * Self.cardSize.width }
        let ys = (0...Constants.rows).map { grid.minY + CGFloat($0) * Self.cardSize.height }
        let vertical = xs.flatMap { x in
            [
                CutMark(from: CGPoint(x: x, y: grid.minY - gap - length), to: CGPoint(x: x, y: grid.minY - gap)),
                CutMark(from: CGPoint(x: x, y: grid.maxY + gap), to: CGPoint(x: x, y: grid.maxY + gap + length)),
            ]
        }
        let horizontal = ys.flatMap { y in
            [
                CutMark(from: CGPoint(x: grid.minX - gap - length, y: y), to: CGPoint(x: grid.minX - gap, y: y)),
                CutMark(from: CGPoint(x: grid.maxX + gap, y: y), to: CGPoint(x: grid.maxX + gap + length, y: y)),
            ]
        }
        return vertical + horizontal
    }

    /// The copies split into pages of nine.
    static func pages(of copies: [ProxyCopy]) -> [[ProxyCopy]] {
        stride(from: 0, to: copies.count, by: cardsPerPage).map {
            Array(copies[$0..<min($0 + cardsPerPage, copies.count)])
        }
    }
}
