import SwiftUI

/// Generic types cannot hold static stored properties.
private enum CardDetailSectionConstants {
    static let cornerRadius: CGFloat = 24
    static let rowHorizontalPadding: CGFloat = 16
    static let rowVerticalPadding: CGFloat = 12
    static let rowMinHeight: CGFloat = 52
    static let headerSpacing: CGFloat = 8
    static let headerPadding: CGFloat = 16
}

/// A titled group of rows on a glass card, with hairlines between the rows.
/// Place it inside a `GlassEffectContainer` with the page's other sections.
struct CardDetailSection<Content: View, Footer: View>: View {
    let title: Text
    let titleStyle: Color
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(alignment: .leading, spacing: CardDetailSectionConstants.headerSpacing) {
            title
                .font(.headline)
                .foregroundStyle(titleStyle)
                .padding(.horizontal, CardDetailSectionConstants.headerPadding)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: .zero) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        if row.id != rows.first?.id {
                            Divider()
                                .padding(.leading, CardDetailSectionConstants.rowHorizontalPadding)
                        }
                        row
                            .padding(.horizontal, CardDetailSectionConstants.rowHorizontalPadding)
                            .padding(.vertical, CardDetailSectionConstants.rowVerticalPadding)
                            .frame(maxWidth: .infinity, minHeight: CardDetailSectionConstants.rowMinHeight, alignment: .leading)
                    }
                }
            }
            .glassEffect(.regular, in: .rect(cornerRadius: CardDetailSectionConstants.cornerRadius))
            footer
                .font(.footnote)
                .padding(.horizontal, CardDetailSectionConstants.headerPadding)
        }
    }
}

extension CardDetailSection where Footer == EmptyView {
    init(title: Text, titleStyle: Color, @ViewBuilder content: () -> Content) {
        self.init(title: title, titleStyle: titleStyle, content: content, footer: { EmptyView() })
    }
}
