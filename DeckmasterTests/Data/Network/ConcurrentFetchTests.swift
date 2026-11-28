import Dispatch
import Testing
@testable import Deckmaster

struct ConcurrentFetchTests {
    @Test func handleRunsOnTheCallersExecutor() async throws {
        let caller = QueueBackedCaller()
        let onCallerQueue = try await caller.collect(Array(1...8), limit: 3)
        #expect(onCallerQueue.count == 8)
        #expect(onCallerQueue.allSatisfy { $0 })
    }

    @Test func handleSeesEveryResultOnce() async throws {
        let caller = QueueBackedCaller()
        let inputs = Array(1...20)
        #expect(try await caller.results(inputs, limit: 4).sorted() == inputs)
    }
}

/// Runs on its own dispatch queue, like a `ModelActor` runs on its context's
/// queue, so the test can tell whether `handle` came back to it.
private actor QueueBackedCaller {
    private static let key = DispatchSpecificKey<Void>()
    private let queue: DispatchSerialQueue

    nonisolated var unownedExecutor: UnownedSerialExecutor { queue.asUnownedSerialExecutor() }

    init() {
        queue = DispatchSerialQueue(label: "ConcurrentFetchTests.caller")
        queue.setSpecific(key: Self.key, value: ())
    }

    func collect(_ inputs: [Int], limit: Int) async throws -> [Bool] {
        var onQueue: [Bool] = []
        try await forEachConcurrently(inputs, limit: limit) { $0 } handle: { _ in
            onQueue.append(DispatchQueue.getSpecific(key: Self.key) != nil)
        }
        return onQueue
    }

    func results(_ inputs: [Int], limit: Int) async throws -> [Int] {
        var seen: [Int] = []
        try await forEachConcurrently(inputs, limit: limit) { $0 } handle: { seen.append($0) }
        return seen
    }
}
