// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AlphaNotes",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "AlphaNotes",
            targets: ["AlphaNotes"]),
    ],
    dependencies: [
        .package(url: "https://github.com/exyte/SVGView.git", from: "1.0.6")
    ],
    targets: [
        .target(
            name: "AlphaNotes",
            dependencies: [
                .product(name: "SVGView", package: "SVGView")
            ]),
        .testTarget(
            name: "AlphaNotesTests",
            dependencies: ["AlphaNotes"]),
    ]
)