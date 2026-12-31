// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CareCircle",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "CareCircle",
            targets: ["CareCircle"]
        ),
    ],
    dependencies: [
        // Firebase iOS SDK can be resolved when ready
        // .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.24.0")
    ],
    targets: [
        .target(
            name: "CareCircle",
            path: "CareCircle"
        )
    ]
)
