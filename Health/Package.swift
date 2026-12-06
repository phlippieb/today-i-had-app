// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Health",
    platforms: [
        .iOS("27.0"),
    ],
    products: [
        .library(
            name: "Health",
            targets: ["Health"],
        ),
    ],
    dependencies: [
      .package(url: "https://github.com/pointfreeco/swift-overture", from: "0.5.0"),
      .package(path: "../Models"),
    ],
    targets: [
        .target(
          name: "Health",
          dependencies: [
            .product(name: "Overture", package: "swift-overture"),
            .product(name: "Models", package: "Models"),
          ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "HealthTests",
            dependencies: ["Health"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
