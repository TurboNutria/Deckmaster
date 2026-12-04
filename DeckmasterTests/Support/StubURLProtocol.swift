import Foundation

/// Answers requests from canned replies, per host so tests can run side by side.
/// Replies are used in order; the last one repeats.
nonisolated final class StubURLProtocol: URLProtocol {
    struct Reply: Sendable {
        let status: Int
        var body = Data()
    }

    private static let replies = LockedBox<[String: [Reply]]>([:])
    private static let counts = LockedBox<[String: Int]>([:])

    static func stub(host: String, replies: [Reply]) {
        self.replies.update { $0[host] = replies }
    }

    static func requestCount(host: String) -> Int {
        counts.value[host, default: 0]
    }

    static func configuration() -> URLSessionConfiguration {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return configuration
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let host = url.host() else { return }
        var reply = Reply(status: 404)
        Self.counts.update { $0[host, default: 0] += 1 }
        Self.replies.update { replies in
            guard var queue = replies[host], let first = queue.first else { return }
            reply = first
            if queue.count > 1 { queue.removeFirst() }
            replies[host] = queue
        }
        if let response = HTTPURLResponse(url: url, statusCode: reply.status, httpVersion: nil, headerFields: nil) {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        client?.urlProtocol(self, didLoad: reply.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
