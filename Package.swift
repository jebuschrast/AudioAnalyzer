// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AudioAnalyzer",
    platforms: [
        .iOS(.v17),
        .watchOS(.v10)
    ],
    products: [
        .library(
            name: "AudioAnalyzer",
            targets: ["AudioAnalyzer"]
        ),
        .library(
            name: "AudioAnalyzerWatch",
            targets: ["AudioAnalyzerWatch"]
        ),
    ],
    dependencies: [
        // Add AudioKit if needed (optional)
        // .package(url: "https://github.com/AudioKit/AudioKit", from: "5.6.0")
    ],
    targets: [
        .target(
            name: "AudioAnalyzer",
            dependencies: []
        ),
        .target(
            name: "AudioAnalyzerWatch",
            dependencies: []
        ),
        .testTarget(
            name: "AudioAnalyzerTests",
            dependencies: ["AudioAnalyzer"]
        ),
    ]
)
