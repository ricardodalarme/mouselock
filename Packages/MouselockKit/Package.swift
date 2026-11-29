// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "MouselockKit",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "MouselockKit", targets: ["MouselockKit"])
    ],
    targets: [
        .target(name: "MouselockKit"),
        .testTarget(name: "MouselockKitTests", dependencies: ["MouselockKit"]),
    ],
    swiftLanguageModes: [.v6]
)
