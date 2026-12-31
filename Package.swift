// swift-tools-version: 6.0
import PackageDescription

// The code that the app and the widget share. The app itself is described in project.yml.
let package = Package(
    name: "Sippet",
    platforms: [.iOS(.v17)],
    products: [.library(name: "SippetKit", targets: ["SippetKit"])],
    targets: [.target(name: "SippetKit", swiftSettings: [.swiftLanguageMode(.v5)])]
)
