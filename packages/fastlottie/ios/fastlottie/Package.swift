// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "fastlottie",
  platforms: [
    .iOS("15.0")
  ],
  products: [
    .library(name: "fastlottie", targets: ["fastlottie"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .target(
      name: "fastlottie",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework")
      ],
      cSettings: [
        .headerSearchPath("include/fastlottie")
      ],
      linkerSettings: [
        .linkedFramework("CoreVideo"),
        .linkedFramework("CoreFoundation"),
        .linkedFramework("UIKit"),
      ]
    )
  ]
)
