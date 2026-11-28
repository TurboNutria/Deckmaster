import SwiftUI

/// Generic types cannot hold static stored properties.
private enum GlassSectionConstants {
    static let cornerRadius: CGFloat = 24
    static let rowHorizontalPadding: CGFloat = 16
    static let rowVerticalPadding: CGFloat = 12
    static let rowMinHeight: CGFloat = 52
    static let headerSpacing: CGFloat = 8
    static let headerPadding: CGFloat = 16
}

/// A titled group of rows on a glass card, with hairlines between the rows.
/// Place it inside a `GlassEffectContainer` with the page's other sections.
struct GlassSection<Content: View, Footer: View>: View {
    let title: Text
    let titleStyle: Color
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(alignment: .leading, spacing: GlassSectionConstants.headerSpacing) {
            title
                .font(.headline)
                .foregroundStyle(titleStyle)
                .padding(.horizontal, GlassSectionConstants.headerPadding)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: .zero) {
                Group(subviews: content) { rows in
                    ForEach(rows) { row in
                        if row.id != rows.first?.id {
                            Divider()
                                .padding(.leading, GlassSectionConstants.rowHorizontalPadding)
                        }
                        row
                            .padding(.horizontal, GlassSectionConstants.rowHorizontalPadding)
                            .padding(.vertical, GlassSectionConstants.rowVerticalPadding)
                            .frame(maxWidth: .infinity, minHeight: GlassSectionConstants.rowMinHeight, alignment: .leading)
                    }
                }
            }
            .glassEffect(.regular, in: .rect(cornerRadius: GlassSectionConstants.cornerRadius))
            footer
                .font(.footnote)
                .padding(.horizontal, GlassSectionConstants.headerPadding)
        }
    }
}

extension GlassSection where Footer == EmptyView {
    init(title: Text, titleStyle: Color, @ViewBuilder content: () -> Content) {
        self.init(title: title, titleStyle: titleStyle, content: content, footer: { EmptyView() })
    }
}
