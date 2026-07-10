// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "iOSMtrls",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "iOSMtrls", targets: ["iOSMtrls"]),
    ],
    targets: [
        .target(
            name: "iOSMtrls",
            path: "Sources",
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableExperimentalFeature("StrictConcurrency"),
            ]
        ),
    ]
)
