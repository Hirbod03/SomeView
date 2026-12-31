// swift-tools-version: 6.0
import PackageDescription

/// Only for tests. The app itself is built by TapLab.xcodeproj.
///
/// Nothing in TapLab/Models needs iOS, so `swift test` runs it straight on a Mac,
/// without a simulator.
let package = Package(
    name: "TapLab",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "TapLabModels", path: "TapLab/Models"),
        .testTarget(name: "TapLabModelsTests", dependencies: ["TapLabModels"], path: "Tests")
    ],
    swiftLanguageModes: [.v5]
)
