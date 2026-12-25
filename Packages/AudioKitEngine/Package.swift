// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AudioKitEngine",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(
            name: "AudioKitEngine",
            targets: ["AudioKitEngine"]
        ),
    ],
    dependencies: [
        .package(path: "../MusicTheoryCore"),
    ],
    targets: [
        .target(
            name: "AudioKitEngine",
            dependencies: ["MusicTheoryCore"]
        ),
        .testTarget(
            name: "AudioKitEngineTests",
            dependencies: ["AudioKitEngine", "MusicTheoryCore"]
        ),
    ]
)
