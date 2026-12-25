// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MusicTheoryCore",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(
            name: "MusicTheoryCore",
            targets: ["MusicTheoryCore"]
        ),
    ],
    targets: [
        .target(
            name: "MusicTheoryCore",
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "MusicTheoryCoreTests",
            dependencies: ["MusicTheoryCore"]
        ),
    ]
)
