// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "yuno",
    platforms: [
        .iOS("14.0")
    ],
    products: [
        .library(name: "yuno", targets: ["yuno"])
    ],
    dependencies: [
        .package(url: "https://github.com/yuno-payments/yuno-sdk-ios", exact: "3.4.0")
    ],
    targets: [
        .target(
            name: "yuno",
            dependencies: [
                .product(name: "SdkPayments-Static", package: "yuno-sdk-ios")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
