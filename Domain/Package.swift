// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "Domain",
  platforms: [
    .iOS("27.0"),
  ],
  products: [
    .library(
      name: "Domain",
      targets: ["Domain"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/pointfreeco/swift-overture", from: "0.5.0"),
    .package(path: "../Models"),
  ],
  targets: [
    .target(
      name: "Domain",
      dependencies: [
        .product(name: "Overture", package: "swift-overture"),
        .product(name: "Models", package: "Models"),
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ],
    ),
    .testTarget(
      name: "DomainTests",
      dependencies: ["Domain"],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ],
    ),
  ]
)
