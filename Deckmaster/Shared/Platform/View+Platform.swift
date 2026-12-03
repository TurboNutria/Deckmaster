import SwiftUI

/// Modifiers that only exist on iOS, under one name that does nothing on the Mac,
/// so screens don't need `#if` for them.
extension View {
    /// The small title in the bar. On the Mac the window title is always small.
    func inlineNavigationTitle() -> some View {
        #if os(iOS)
        navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }

    /// A search field that stays visible instead of hiding under the title.
    func searchableAlwaysVisible(text: Binding<String>, prompt: Text) -> some View {
        #if os(iOS)
        searchable(text: text, placement: .navigationBarDrawer(displayMode: .always), prompt: prompt)
        #else
        searchable(text: text, prompt: prompt)
        #endif
    }

    func noAutocapitalization() -> some View {
        #if os(iOS)
        textInputAutocapitalization(.never)
        #else
        self
        #endif
    }

    func wordAutocapitalization() -> some View {
        #if os(iOS)
        textInputAutocapitalization(.words)
        #else
        self
        #endif
    }

    func numberPadKeyboard() -> some View {
        #if os(iOS)
        keyboardType(.numberPad)
        #else
        self
        #endif
    }

    /// The background behind a navigation stack's pages.
    func navigationBackground(_ style: some ShapeStyle) -> some View {
        #if os(iOS)
        containerBackground(style, for: .navigation)
        #else
        background(style)
        #endif
    }

    /// Full screen on iOS; a sheet on the Mac, where there's no full-screen cover.
    func fullScreenCoverOrSheet(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> some View) -> some View {
        #if os(iOS)
        fullScreenCover(isPresented: isPresented, content: content)
        #else
        sheet(isPresented: isPresented, content: content)
        #endif
    }

    /// The card grows out of its thumbnail on iOS. The Mac has no zoom transition.
    func zoomTransition(sourceID: some Hashable, in namespace: Namespace.ID) -> some View {
        #if os(iOS)
        navigationTransition(.zoom(sourceID: sourceID, in: namespace))
        #else
        self
        #endif
    }
}
