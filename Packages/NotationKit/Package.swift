// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "NotationKit",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(
            name: "NotationKit",
            targets: ["NotationKit"]
        ),
    ],
    dependencies: [
        .package(path: "../MusicTheoryCore"),
    ],
    targets: [
        .target(
            name: "NotationKit",
            dependencies: ["MusicTheoryCore"]
        ),
        .testTarget(
            name: "NotationKitTests",
            dependencies: ["NotationKit", "MusicTheoryCore"]
        ),
    ]
)
