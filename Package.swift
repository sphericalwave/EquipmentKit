// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EquipmentKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "EquipmentKit", targets: ["EquipmentKit"]),
    ],
    targets: [
        .target(name: "EquipmentKit"),
        .testTarget(name: "EquipmentKitTests", dependencies: ["EquipmentKit"]),
    ]
)
