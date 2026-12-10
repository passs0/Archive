// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Archive",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Archive", targets: ["Archive"])
    ],
    targets: [
        .executableTarget(
            name: "Archive",
            path: "Sources/Archive",
            swiftSettings: [
                .unsafeFlags(["-Osize"])
            ],
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-dead_strip"])
            ]
        )
    ]
)
