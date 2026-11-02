// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CapacitorTelebirrPay",
    platforms: [.iOS(.v15)],
    products: [
        .library(
            name: "CapacitorTelebirrPay",
            targets: ["TelebirrPayPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor-swift-pm.git", from: "8.0.0")
    ],
    targets: [
        // Vendor SDK (static, local-file only). Use the same xcframework for test and production.
        .binaryTarget(
            name: "EthiopiaPaySDK",
            path: "ios/EthiopiaPaySDK.xcframework"),
        // Objective-C shim that calls the SDK exactly as the vendor demo does, so no Swift
        // name-import guesswork is needed for `+sharedManager` / the delegate protocol.
        .target(
            name: "TelebirrPayBridge",
            dependencies: ["EthiopiaPaySDK"],
            path: "ios/Sources/TelebirrPayBridge"),
        .target(
            name: "TelebirrPayPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor-swift-pm"),
                .product(name: "Cordova", package: "capacitor-swift-pm"),
                "TelebirrPayBridge"
            ],
            path: "ios/Sources/TelebirrPayPlugin")
    ]
)
