// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CoachingEngine",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(
            name: "CoachingEngine",
            targets: ["CoachingEngine"]
        ),
    ],
    dependencies: [
        .package(path: "../MusicTheoryCore"),
    ],
    targets: [
        .target(
            name: "CoachingEngine",
            dependencies: ["MusicTheoryCore"]
        ),
        .testTarget(
            name: "CoachingEngineTests",
            dependencies: ["CoachingEngine", "MusicTheoryCore"]
        ),
    ]
)
