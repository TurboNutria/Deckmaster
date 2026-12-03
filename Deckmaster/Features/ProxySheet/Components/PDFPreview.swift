import PDFKit
import SwiftUI

/// The proxy pages as PDFKit shows them, scrolled page by page.
struct PDFPreview {
    let data: Data

    private func makePDFView() -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.backgroundColor = .clear
        view.document = PDFDocument(data: data)
        return view
    }

    private func update(_ view: PDFView) {
        guard view.document?.dataRepresentation() != data else { return }
        view.document = PDFDocument(data: data)
    }
}

#if os(iOS)
extension PDFPreview: UIViewRepresentable {
    func makeUIView(context: Context) -> PDFView { makePDFView() }
    func updateUIView(_ view: PDFView, context: Context) { update(view) }
}
#else
extension PDFPreview: NSViewRepresentable {
    func makeNSView(context: Context) -> PDFView { makePDFView() }
    func updateNSView(_ view: PDFView, context: Context) { update(view) }
}
#endif
