// swift-tools-version: 6.0
import PackageDescription

let settings: [SwiftSetting] = [.swiftLanguageMode(.v5)]

let package = Package(
    name: "Sippet",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "Sippet", targets: ["Sippet"]),
        .library(name: "SippetWidget", targets: ["SippetWidget"]),
        .library(name: "SippetKit", targets: ["SippetKit"]),
    ],
    targets: [
        .target(name: "SippetKit", swiftSettings: settings),
        .target(name: "Sippet", dependencies: ["SippetKit"], swiftSettings: settings),
        .target(
            name: "SippetWidget",
            dependencies: ["SippetKit"],
            swiftSettings: settings,
            // xtool starts widgets through NSExtensionMain, so the linker thinks nobody uses the widget's own
            // main and throws the whole widget away. This keeps it.
            linkerSettings: [.unsafeFlags(["-Xlinker", "-u", "-Xlinker", "_main"])]
        ),
    ]
)
