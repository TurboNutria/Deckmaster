import UIKit

/// Draws the proxy pages: each card's art at real size, a small "Playtest"
/// label on its bottom edge, and cut marks in the margins. A card without
/// art gets a grey card with its name.
enum ProxyPDFRenderer {
    private enum Constants {
        static let cutMarkWidth: CGFloat = 0.5
        static let cutMarkGrey: CGFloat = 0.45
        static let placeholderGrey: CGFloat = 0.9
        static let placeholderBorderWidth: CGFloat = 0.5
        static let nameFontSize: CGFloat = 14
        static let nameInset: CGFloat = 12
        static let labelFontSize: CGFloat = 5
        static let labelHorizontalPadding: CGFloat = 3
        static let labelVerticalPadding: CGFloat = 1
        static let labelBottomInset: CGFloat = 4
        static let labelOpacity: CGFloat = 0.7
    }

    static func render(
        _ copies: [ProxyCopy],
        paper: PaperSize,
        images: [URL: UIImage],
        playtestLabel: String
    ) -> Data {
        let layout = ProxySheetLayout(paper: paper)
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: layout.paper))
        return renderer.pdfData { context in
            for page in ProxySheetLayout.pages(of: copies) {
                context.beginPage()
                for (index, copy) in page.enumerated() {
                    let rect = layout.cardRect(at: index)
                    if let image = copy.imageBaseURL.flatMap({ images[$0] }) {
                        image.draw(in: rect)
                    } else {
                        drawPlaceholder(named: copy.name, in: rect)
                    }
                    drawLabel(playtestLabel, in: rect)
                }
                drawCutMarks(layout.cutMarks, in: context.cgContext)
            }
        }
    }

    private static func drawPlaceholder(named name: String, in rect: CGRect) {
        UIColor(white: Constants.placeholderGrey, alpha: 1).setFill()
        UIRectFill(rect)
        UIColor.gray.setStroke()
        let border = UIBezierPath(rect: rect)
        border.lineWidth = Constants.placeholderBorderWidth
        border.stroke()
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: Constants.nameFontSize),
            .foregroundColor: UIColor.black,
            .paragraphStyle: style,
        ]
        let text = NSAttributedString(string: name, attributes: attributes)
        let bounds = rect.insetBy(dx: Constants.nameInset, dy: Constants.nameInset)
        let height = text.boundingRect(with: bounds.size, options: .usesLineFragmentOrigin, context: nil).height
        text.draw(with: CGRect(x: bounds.minX, y: bounds.midY - height / 2, width: bounds.width, height: height), options: .usesLineFragmentOrigin, context: nil)
    }

    private static func drawLabel(_ label: String, in rect: CGRect) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: Constants.labelFontSize),
            .foregroundColor: UIColor.white,
        ]
        let text = NSAttributedString(string: label.uppercased(), attributes: attributes)
        let size = text.size()
        let background = CGRect(
            x: rect.midX - size.width / 2 - Constants.labelHorizontalPadding,
            y: rect.maxY - Constants.labelBottomInset - size.height - Constants.labelVerticalPadding * 2,
            width: size.width + Constants.labelHorizontalPadding * 2,
            height: size.height + Constants.labelVerticalPadding * 2
        )
        UIColor.black.withAlphaComponent(Constants.labelOpacity).setFill()
        UIBezierPath(roundedRect: background, cornerRadius: background.height / 2).fill()
        text.draw(at: CGPoint(x: background.minX + Constants.labelHorizontalPadding, y: background.minY + Constants.labelVerticalPadding))
    }

    private static func drawCutMarks(_ marks: [ProxySheetLayout.CutMark], in context: CGContext) {
        context.setStrokeColor(UIColor(white: Constants.cutMarkGrey, alpha: 1).cgColor)
        context.setLineWidth(Constants.cutMarkWidth)
        for mark in marks {
            context.move(to: mark.from)
            context.addLine(to: mark.to)
        }
        context.strokePath()
    }
}
