// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ChoppedUI",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "ChoppedUI", targets: ["ChoppedUI"]),
    ],
    targets: [
        .target(name: "ChoppedUI", resources: [.process("Resources")]),
        .testTarget(name: "ChoppedUITests", dependencies: ["ChoppedUI"]),
    ],
    swiftLanguageModes: [.v5]
)
