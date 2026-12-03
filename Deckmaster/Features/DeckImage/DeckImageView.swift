import SwiftUI

/// A preview of the deck's image, a switch for its record, and the share sheet.
struct DeckImageView: View {
    private enum Constants {
        static let previewPadding: CGFloat = 16
        static let previewCornerRadius: CGFloat = 16
        static let previewBorderWidth: CGFloat = 1
        static let failedSymbol = "photo.badge.exclamationmark"
    }

    @State private var viewModel: DeckImageViewModel
    /// Rendered once loaded and again when the record switch changes, not on every redraw.
    @State private var rendered: PlatformImage?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    init(viewModel: DeckImageViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Constants.previewPadding) {
                    Toggle(.deckImageRecordToggle, isOn: $viewModel.includesRecord)
                        .padding(.horizontal)
                    if let rendered {
                        Image(platformImage: rendered)
                            .resizable()
                            .scaledToFit()
                            .clipShape(.rect(cornerRadius: Constants.previewCornerRadius))
                            // The image is painted in the page's own colours, so its edge needs a line.
                            .overlay {
                                RoundedRectangle(cornerRadius: Constants.previewCornerRadius)
                                    .strokeBorder(.separator, lineWidth: Constants.previewBorderWidth)
                            }
                            .accessibilityLabel(Text(.deckImageTitle))
                    }
                }
                .padding(Constants.previewPadding)
            }
            .background(.themeGroupedBackground)
            .overlay {
                if rendered == nil {
                    if viewModel.state == .loaded {
                        ContentUnavailableView(.deckImageFailedLabel, systemImage: Constants.failedSymbol)
                    } else {
                        ProgressView(.deckImageLoadingLabel)
                    }
                }
            }
            .navigationTitle(.deckImageTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonDoneButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if let rendered {
                        let file = DeckImageFile(image: rendered, name: viewModel.content.name)
                        ShareLink(item: file, preview: SharePreview(viewModel.content.name, image: Image(platformImage: rendered)))
                    }
                }
            }
            .task {
                await viewModel.load()
                render()
            }
            .onChange(of: viewModel.includesRecord) { render() }
            .onChange(of: theme) { render() }
            .onChange(of: colorScheme) { render() }
        }
        .sheetFrame()
    }

    private func render() {
        rendered = viewModel.renderedImage(theme: theme, colorScheme: colorScheme)
    }
}
