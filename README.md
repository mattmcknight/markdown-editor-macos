# Markdown Editor for macOS

A lightweight, native markdown editor with live preview, syntax highlighting, and table rendering. Built with SwiftUI and Apple's [swift-markdown](https://github.com/apple/swift-markdown) library.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)

## Download

**[Download Markdown Editor v1.0](https://github.com/mattmcknight/markdown-editor-macos/releases/latest)**

1. Download `MarkdownEditor-v1.0.zip` from the link above
2. Unzip the file
3. Drag **Markdown Editor.app** into your Applications folder
4. Double-click to open (you may need to right-click > Open the first time)

> **Note:** This app is not signed with an Apple Developer certificate. On first launch, macOS may show a warning. Right-click the app and choose **Open** to bypass Gatekeeper.

## Features

- **Split-pane editing** -- write markdown on the left, see a live preview on the right
- **Syntax highlighting** -- headings, bold, italic, code, links, lists, and more are color-coded in the editor
- **Table rendering** -- tables display as a proper grid with borders, header styling, and column alignment
- **Live validation** -- catches unclosed code fences, broken links, and unpaired emphasis markers
- **Keyboard shortcuts** -- Cmd+B (bold), Cmd+I (italic), Cmd+K (link), Cmd+Shift+K (code block)
- **Document-based** -- open, edit, and save `.md` files natively; set as your default markdown editor

## Building from Source

Requires Xcode 15+ or the Swift 5.9+ toolchain.

```bash
swift build -c release
```

The built binary is at `.build/release/MarkdownEditor`. Copy it into `Markdown Editor.app/Contents/MacOS/` to update the app bundle.
