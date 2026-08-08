// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LinkRouter",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "LinkRouter", targets: ["LinkRouter"])
    ],
    targets: [
        .executableTarget(
            name: "LinkRouter",
            path: "Sources"
        ),
        .testTarget(
            name: "LinkRouterTests",
            dependencies: ["LinkRouter"],
            path: "Tests"
        )
    ]
)
