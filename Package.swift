// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Mosaic",
    platforms: [
        .iOS(.v18),
        .tvOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(name: "Mosaic", targets: ["Mosaic"]),
    ],
    dependencies: [
        .package(url: "https://github.com/wells-consulting/Motley", from: "1.2.0"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", from: "0.63.0"),
    ],
    targets: [
        .target(
            name: "Mosaic",
            dependencies: [ "Motley" ],
            path: "Sources",
            resources: [
                .process("PrivacyInfo.xcprivacy"),
                .process("Resources/Media.xcassets"),
            ],
            swiftSettings: [
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("ExistentialAny"),
            ],
            plugins: [
                .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins"),
            ],
        ),
        .testTarget(
            name: "Tests",
            dependencies: ["Mosaic"],
            path: "Tests",
        ),
    ],
)
