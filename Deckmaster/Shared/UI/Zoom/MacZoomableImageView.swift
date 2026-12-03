#if os(macOS)
import SwiftUI

/// The Mac's zoomable image: pinch on the trackpad or double-click to zoom,
/// then drag to pan. Same name and inputs as the iOS view.
struct ZoomableImageView: View {
    private enum Constants {
        static let minScale: CGFloat = 1
        static let maxScale: CGFloat = 4
        static let doubleClickScale: CGFloat = 2
    }

    let image: PlatformImage
    /// Corner radius as a fraction of the fitted width, so it scales with the zoom.
    var cornerRatio: CGFloat = .zero

    @State private var scale = Constants.minScale
    @GestureState private var pinch = Constants.minScale
    @State private var offset = CGSize.zero
    @GestureState private var drag = CGSize.zero

    var body: some View {
        GeometryReader { proxy in
            let fitted = fittedSize(in: proxy.size)
            Image(platformImage: image)
                .resizable()
                .frame(width: fitted.width, height: fitted.height)
                .clipShape(.rect(cornerRadius: fitted.width * cornerRatio))
                .scaleEffect(clamped(scale * pinch))
                .offset(x: offset.width + drag.width, y: offset.height + drag.height)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .contentShape(.rect)
                .gesture(magnify)
                .gesture(pan, isEnabled: scale > Constants.minScale)
                .onTapGesture(count: 2, perform: toggleZoom)
        }
    }

    private var magnify: some Gesture {
        MagnifyGesture()
            .updating($pinch) { value, pinch, _ in pinch = value.magnification }
            .onEnded { value in
                scale = clamped(scale * value.magnification)
                if scale == Constants.minScale { offset = .zero }
            }
    }

    private var pan: some Gesture {
        DragGesture()
            .updating($drag) { value, drag, _ in drag = value.translation }
            .onEnded { value in
                offset.width += value.translation.width
                offset.height += value.translation.height
            }
    }

    private func toggleZoom() {
        withAnimation {
            scale = scale > Constants.minScale ? Constants.minScale : Constants.doubleClickScale
            offset = .zero
        }
    }

    private func clamped(_ value: CGFloat) -> CGFloat {
        min(max(value, Constants.minScale), Constants.maxScale)
    }

    private func fittedSize(in container: CGSize) -> CGSize {
        let size = image.size
        guard size.width > .zero, size.height > .zero else { return container }
        let fit = min(container.width / size.width, container.height / size.height)
        return CGSize(width: size.width * fit, height: size.height * fit)
    }
}
#endif
