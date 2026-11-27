/// Runs `fetch` for every input with at most `limit` running at once, and hands
/// each result to `handle` one at a time on the caller's actor, in completion order.
///
/// `fetch` runs off the caller so network work overlaps; `handle` stays on the
/// caller so it can touch the caller's model context.
nonisolated func forEachConcurrently<Input: Sendable, Output: Sendable>(
    _ inputs: [Input],
    limit: Int,
    fetch: @escaping @Sendable (Input) async throws -> Output,
    handle: (Output) async throws -> Void
) async throws {
    try await withThrowingTaskGroup(of: Output.self) { group in
        var pending = inputs.makeIterator()
        for _ in 0..<max(1, limit) {
            guard let input = pending.next() else { break }
            group.addTask { try await fetch(input) }
        }
        while let output = try await group.next() {
            try await handle(output)
            if let input = pending.next() {
                group.addTask { try await fetch(input) }
            }
        }
    }
}
