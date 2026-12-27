// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "github-gfm",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "GitHub GFM", targets: ["GitHub GFM"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/commonmark", branch: "main"),
        .package(url: "https://github.com/rule-codes/github-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main"),
    ],
    targets: [
        .target(
            name: "GitHub GFM",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "CommonMark", package: "commonmark"),
                .product(name: "GitHub", package: "github-publications"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "GitHub GFM Tests",
            dependencies: [
                .target(name: "GitHub GFM"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "CommonMark", package: "commonmark"),
                .product(name: "Text", package: "text"),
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
