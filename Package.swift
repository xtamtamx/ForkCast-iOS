// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ForkCast",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "ForkCast",
            targets: ["ForkCast"]),
    ],
    dependencies: [
        .package(url: "https://github.com/supabase-community/supabase-swift.git", from: "2.0.0"),
    ],
    targets: [
        .target(
            name: "ForkCast",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift"),
            ]),
        .testTarget(
            name: "ForkCastTests",
            dependencies: ["ForkCast"]),
    ]
)