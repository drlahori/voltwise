// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Voltwise",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Voltwise",
            path: "Sources/Voltwise"
        )
    ]
)
