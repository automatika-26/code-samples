// swift-tools-version: 6.2
import PackageDescription

// Граф модулей (стрелка — «зависит от»):
//
//   IDOL (app target) ──▶ AppComposition ──▶ HomeFeature ──┐
//                                       ├──▶ ProductFeature ┼──▶ Arch
//                                       │                   └──▶ DesignSystem
//                                       ├──▶ CatalogAPI
//                                       └──▶ Cart
//
// Фичи не знают друг о друге, о CatalogAPI и о Cart: каждая объявляет свои
// протоколы, а адаптеры в AppComposition (composition root) связывают модули.

let package = Package(
    name: "Modules",
    defaultLocalization: "ru",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "AppComposition", targets: ["AppComposition"]),
        .library(name: "Arch", targets: ["Arch"]),
        .library(name: "Cart", targets: ["Cart"]),
        .library(name: "CatalogAPI", targets: ["CatalogAPI"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "HomeFeature", targets: ["HomeFeature"]),
        .library(name: "ProductFeature", targets: ["ProductFeature"]),
    ],
    targets: [
        .target(
            name: "AppComposition",
            dependencies: ["Arch", "Cart", "CatalogAPI", "DesignSystem", "HomeFeature", "ProductFeature"],
            path: "Sources/AppComposition"
        ),
        .target(
            name: "Arch",
            path: "Sources/Arch"
        ),
        .target(
            name: "Cart",
            path: "Sources/Cart"
        ),
        .target(
            name: "CatalogAPI",
            path: "Sources/CatalogAPI",
            resources: [.copy("Resources/Fixtures"), .copy("Resources/Media")]
        ),
        .target(
            name: "DesignSystem",
            path: "Sources/DesignSystem",
            resources: [.copy("Resources/Fonts")]
        ),
        .target(
            name: "HomeFeature",
            dependencies: ["Arch", "DesignSystem"],
            path: "Sources/HomeFeature"
        ),
        .target(
            name: "ProductFeature",
            dependencies: ["Arch", "DesignSystem"],
            path: "Sources/ProductFeature"
        ),

        .testTarget(
            name: "AppCompositionTests",
            dependencies: ["AppComposition", "CatalogAPI", "HomeFeature", "ProductFeature", "Cart"],
            path: "Tests/AppCompositionTests"
        ),
        .testTarget(name: "ArchTests", dependencies: ["Arch"], path: "Tests/ArchTests"),
        .testTarget(name: "CartTests", dependencies: ["Cart"], path: "Tests/CartTests"),
        .testTarget(name: "CatalogAPITests", dependencies: ["CatalogAPI"], path: "Tests/CatalogAPITests"),
        .testTarget(name: "HomeFeatureTests", dependencies: ["HomeFeature"], path: "Tests/HomeFeatureTests"),
        .testTarget(name: "ProductFeatureTests", dependencies: ["ProductFeature"], path: "Tests/ProductFeatureTests"),
    ],
    swiftLanguageModes: [.v6]
)
