// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MarkdownEditor",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "MarkdownEditor", targets: ["MarkdownEditor"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-markdown.git", from: "0.3.0")
    ],
    targets: [
        .executableTarget(
            name: "MarkdownEditor",
            dependencies: [
                .product(name: "Markdown", package: "swift-markdown")
            ],
            resources: [
                .process("../../Resources")
            ]
        ),
        .testTarget(
            name: "MarkdownEditorTests",
            dependencies: [
                "MarkdownEditor",
                .product(name: "Markdown", package: "swift-markdown")
            ]
        )
    ]
)
