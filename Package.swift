// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "com-movableink-cordova-sdk",
    platforms: [.iOS(.v13)],
    products: [
        .library(name: "com-movableink-cordova-sdk", targets: ["com-movableink-cordova-sdk"])
    ],
    dependencies: [
        // cordova-ios requires this exact form. It replaces it with a local path when the plugin is installed.
        .package(url: "https://github.com/apache/cordova-ios.git", branch: "master"),
        .package(url: "https://github.com/movableink/ios-sdk", exact: "3.0.0")
    ],
    targets: [
        .target(
            name: "com-movableink-cordova-sdk",
            dependencies: [
                .product(name: "Cordova", package: "cordova-ios"),
                .product(name: "MovableInk", package: "ios-sdk")
            ],
            path: "src/ios"
        )
    ]
)
