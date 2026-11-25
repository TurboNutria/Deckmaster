// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "DeckmasterDomain",
    platforms: [.iOS("27.0"), .macOS("27.0"), .watchOS("27.0")],
    products: [
        .library(name: "DeckmasterDomain", targets: ["DeckmasterDomain"]),
    ],
    targets: [
        .target(name: "DeckmasterDomain", swiftSettings: swiftSettings),
        .testTarget(
            name: "DeckmasterDomainTests",
            dependencies: ["DeckmasterDomain"],
            swiftSettings: swiftSettings
        ),
    ]
)
