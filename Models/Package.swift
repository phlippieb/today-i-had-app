// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "Models",
  platforms: [
    .iOS("27.0"),
  ],
  products: [
    .library(
      name: "Models",
      targets: ["Models"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/pointfreeco/swift-tagged", from: "0.6.0"),
    .package(url: "https://github.com/pointfreeco/swift-overture", from: "0.5.0"),
  ],
  targets: [
    .target(
      name: "Models",
      dependencies: [
        .product(name: "Tagged", package: "swift-tagged"),
        .product(name: "Overture", package: "swift-overture")
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ],
    ),
    .testTarget(
      name: "ModelsTests",
      dependencies: [
        "Models",
        .product(name: "Overture", package: "swift-overture")
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ],
    ),
  ]
)
