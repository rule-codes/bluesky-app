// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "bluesky-app",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Bluesky App", targets: ["Bluesky App"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/bluesky", branch: "main"),
        .package(url: "https://github.com/rule-codes/bluesky-atproto", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
    ],
    targets: [
        .target(
            name: "Bluesky App",
            dependencies: [
                .product(name: "Bluesky", package: "bluesky"),
                .product(name: "Bluesky Atproto", package: "bluesky-atproto"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "ISO 8601", package: "iso-8601"),
            ]
        ),
        .testTarget(
            name: "Bluesky App Tests",
            dependencies: [
                .target(name: "Bluesky App"),
                .product(name: "Bluesky Atproto", package: "bluesky-atproto"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "ISO 8601", package: "iso-8601"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
