import SwiftUI

/// An alert with a name field, for creating or renaming a binder.
/// The confirm button stays off while the name is blank.
struct BinderNameAlert: ViewModifier {
    let title: LocalizedStringResource
    let confirmLabel: LocalizedStringResource
    @Binding var isPresented: Bool
    let initialName: String
    let onConfirm: (String) -> Void

    @State private var name = ""

    func body(content: Content) -> some View {
        content
            .alert(Text(title), isPresented: $isPresented) {
                TextField(String(localized: .bindersNameField), text: $name)
                    .textInputAutocapitalization(.words)
                Button(.commonCancelButton, role: .cancel) {}
                Button(confirmLabel) { onConfirm(name) }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .onChange(of: isPresented) { _, presented in
                if presented { name = initialName }
            }
    }
}

extension View {
    func binderNameAlert(
        _ title: LocalizedStringResource,
        confirmLabel: LocalizedStringResource,
        isPresented: Binding<Bool>,
        initialName: String = "",
        onConfirm: @escaping (String) -> Void
    ) -> some View {
        modifier(BinderNameAlert(
            title: title, confirmLabel: confirmLabel, isPresented: isPresented, initialName: initialName, onConfirm: onConfirm
        ))
    }
}
