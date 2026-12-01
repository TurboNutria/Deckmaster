/// The sheets the binder page opens, one at a time.
enum BinderDetailSheet: String, Identifiable {
    case addCards
    case cover

    var id: String { rawValue }
}
