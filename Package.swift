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
    dependencies: [
        // Test-only. SwiftPM's target-based dependency resolution means
        // consumers of the `iOSMtrls` library never fetch it.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.0"),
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
        .testTarget(
            name: "iOSMtrlsTests",
            dependencies: [
                "iOSMtrls",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests/iOSMtrlsTests",
            exclude: ["Snapshots/__Snapshots__"],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableExperimentalFeature("StrictConcurrency"),
            ]
        ),
    ]
)
