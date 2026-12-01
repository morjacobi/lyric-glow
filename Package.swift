// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "LyricGlow",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "LyricGlow", targets: ["LyricGlow"]),
    ],
    targets: [
        .target(name: "LyricGlowCore"),
        .executableTarget(name: "LyricGlow", dependencies: ["LyricGlowCore"]),
        .testTarget(name: "LyricGlowCoreTests", dependencies: ["LyricGlowCore"]),
    ],
    swiftLanguageModes: [.v5]
)
