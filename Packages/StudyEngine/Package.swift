// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "StudyEngine",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(
            name: "StudyEngine",
            targets: ["StudyEngine"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/open-spaced-repetition/swift-fsrs.git", from: "6.0.0"),
        .package(path: "../MusicTheoryCore"),
    ],
    targets: [
        .target(
            name: "StudyEngine",
            dependencies: [
                .product(name: "FSRS", package: "swift-fsrs"),
                "MusicTheoryCore",
            ]
        ),
        .testTarget(
            name: "StudyEngineTests",
            dependencies: ["StudyEngine", "MusicTheoryCore"]
        ),
    ]
)
