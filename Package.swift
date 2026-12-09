// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "StaqWallet",
    platforms: [
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "StaqWallet",
            targets: ["StaqWalletTarget"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/staqio/TrustlessSDK", exact: "2.0.0-beta.1"),
        .package(url: "https://github.com/regulaforensics/DocumentReader-Swift-Package", exact: "9.9.7126"),
        .package(url: "https://github.com/regulaforensics/DocumentReaderBounds-Swift-Package", exact: "9.9.21000"),
        .package(url: "https://github.com/regulaforensics/FaceCoreBasic-Swift-Package", exact: "8.4.2746"),
        .package(url: "https://github.com/regulaforensics/FaceSDK-Swift-Package", exact: "8.4.5062")
    ],
    targets: [
        .binaryTarget(
            name: "StaqWallet",
            path: "Sources/StaqWallet.xcframework"
        ),
        .target(
            name: "StaqWalletTarget",
            dependencies: [
                .target(name: "StaqWallet"),
                .product(name: "TrustlessSDK", package: "TrustlessSDK"),
                .product(name: "DocumentReader", package: "documentreader-swift-package"),
                .product(name: "Bounds", package: "documentreaderbounds-swift-package"),
                .product(name: "FaceCoreBasic", package: "facecorebasic-swift-package"),
                .product(name: "FaceSDK", package: "facesdk-swift-package")
            ],
            path: "Sources/StaqWalletTarget",
            sources: ["Exports.swift"],
            linkerSettings: [
                .linkedFramework("PassKit")
            ]
        )
    ]
)