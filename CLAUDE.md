# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

A native macOS markdown editor built with Swift Package Manager and SwiftUI. Uses Apple's `swift-markdown` library for parsing. Targets macOS 13+.

## Build & Run

```bash
# Build
swift build

# Run (opens as a document-based macOS app)
swift run

# Build for release
swift build -c release

# The pre-built app bundle lives at "Markdown Editor.app/"
```

No test target exists yet. No linter is configured.

## Architecture

This is a SwiftUI document-based app (`DocumentGroup` + `FileDocument`) with a split-pane editor/preview layout.

**Data flow:** `MarkdownEditorApp` → `DocumentGroup(MarkdownDocument)` → `ContentView` → `EditorView` (left) + `PreviewView` (right)

Key architectural decisions:

- **Editor** is an `NSViewRepresentable` wrapping `NSTextView` (not SwiftUI `TextEditor`), via `MarkdownTextView` subclass. This gives direct access to `NSTextStorage` for syntax highlighting.
- **Preview** renders markdown to `NSAttributedString` using a `MarkupVisitor` (`MarkdownRenderer`) from the `swift-markdown` library, displayed in a read-only `NSTextView`.
- **Syntax highlighting** (`SyntaxHighlighter`) applies regex-based rules directly to `NSTextStorage` attributes. Runs on every edit after a 150ms debounce.
- **Validation** (`MarkdownValidator`) checks for unclosed code fences, inline code, broken links, and unclosed emphasis. Errors surface as underline highlights in the editor and a count badge in the toolbar.
- **Formatting commands** (bold, italic, link, code block) use `NotificationCenter` to bridge from `AppCommands` menu items to `MarkdownTextView`.

All source is under `Sources/MarkdownEditor/` with subdirectories: `App/`, `Editor/`, `Models/`, `Parser/`, `Views/`, `Utilities/`.
