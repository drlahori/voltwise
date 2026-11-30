// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "BatteryBuddy",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "BatteryBuddy",
            path: "Sources/BatteryBuddy"
        )
    ]
)
