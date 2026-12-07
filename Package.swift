// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "LifeXCore",
    platforms: [.macOS(.v13)],
    products: [.library(name: "LifeXCore", targets: ["LifeXCore"])],
    targets: [
        .target(name: "LifeXCore"),
        .testTarget(name: "LifeXCoreTests", dependencies: ["LifeXCore"]),
        .systemLibrary(name: "SQLite3", path: "BaselineTests/Sources/SQLite3"),
        .target(name: "StyleXCore", dependencies: ["SQLite3"], path: "NativeRehearsal/ClassPilotPro/Features/StyleX/Core"),
        .testTarget(name: "StyleXCoreTests", dependencies: ["StyleXCore"])
    ]
)
