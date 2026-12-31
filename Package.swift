// swift-tools-version: 6.0
import PackageDescription

/// Only for tests. The app itself is built by SomeView.xcodeproj.
///
/// Nothing in SomeView/Models needs iOS, so `swift test` runs it straight on a Mac,
/// without a simulator. The app icons take their colors from the two files in Design.
let package = Package(
    name: "SomeView",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "SomeViewLogic", path: "SomeView",
                sources: ["Models", "Design/Palette.swift", "Design/Pigment.swift"]),
        .testTarget(name: "SomeViewLogicTests", dependencies: ["SomeViewLogic"], path: "Tests")
    ],
    swiftLanguageModes: [.v5]
)
