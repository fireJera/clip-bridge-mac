// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClipBridge",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "ClipBridge",
            targets: ["ClipBridge"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle.git", from: "2.0.0")
    ],
    targets: [
        .executableTarget(
            name: "ClipBridge",
            dependencies: [
                .product(name: "Sparkle", package: "Sparkle")
            ],
            path: "ClipBridge",
            exclude: ["Info.plist"],
            resources: [
                .process("Assets.xcassets")
            ],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("Foundation")
            ]
        )
    ]
)
