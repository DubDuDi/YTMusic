// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "YTMusicCore",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "YTMusicCore", targets: ["YTMusicCore"]),
    ],
    targets: [
        .target(name: "YTMusicCore"),
        .testTarget(
            name: "YTMusicCoreTests",
            dependencies: ["YTMusicCore"],
            resources: [.copy("Fixtures")]
        ),
    ]
)
