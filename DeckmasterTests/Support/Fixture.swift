import Foundation

nonisolated enum Fixture {
    private final class BundleToken {}

    static func data(_ name: String, extension fileExtension: String = "json") throws -> Data {
        let bundle = Bundle(for: BundleToken.self)
        guard let url = bundle.url(forResource: name, withExtension: fileExtension) else {
            throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: "\(name).\(fileExtension)"])
        }
        return try Data(contentsOf: url)
    }

    static func text(_ name: String) throws -> String {
        String(decoding: try data(name, extension: "txt"), as: UTF8.self)
    }

    static func decode<Value: Decodable>(_ name: String, as type: Value.Type = Value.self) throws -> Value {
        try JSONDecoder().decode(Value.self, from: data(name))
    }
}
