// swift-tools-version:6.2
import PackageDescription

let package = Package(
    name: "DiamondDozen",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(
            name: "DiamondDozen",
            path: "Sources/DiamondDozen"
        )
    ]
)
