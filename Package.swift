// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SwiftTestCommonsMacros",
    platforms: [.macOS(.v13), .iOS(.v17)],
    products: [.library(name: "SwiftTestCommonsMacros", targets: ["SwiftTestCommonsMacros"])],
    dependencies: [.package(url: "https://github.com/swiftlang/swift-syntax.git", "600.0.0"..<"700.0.0")],
    targets: [
        .target(
            name: "SwiftTestCommonsMacros",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax"),
            ]),
        .testTarget(
            name: "SwiftTestCommonsMacrosTests",
            dependencies: [
                "SwiftTestCommonsMacros",
                .product(name: "SwiftDiagnostics", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]),
    ],
    swiftLanguageModes: [.v6]
)
