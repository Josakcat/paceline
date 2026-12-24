// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Paceline",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Paceline", dependencies: ["PacelineCore"], path: "Sources/Paceline"),
        // The shared Rust core (paceline-core): a universal static lib, put here by scripts/sync-core.sh.
        .binaryTarget(name: "paceline_coreFFI", path: "Frameworks/paceline_coreFFI.xcframework"),
        // UniFFI's generated Swift for it, in Swift 5 mode as generated.
        .target(name: "PacelineCore", dependencies: ["paceline_coreFFI"], path: "Sources/PacelineCore",
                swiftSettings: [.swiftLanguageMode(.v5)]),
    ]
)
