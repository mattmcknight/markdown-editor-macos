import AppKit

struct SyntaxHighlighter {
    struct Rule {
        let pattern: NSRegularExpression
        let attributes: [NSAttributedString.Key: Any]
    }

    private static let baseFont = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
    private static let boldFont = NSFont.monospacedSystemFont(ofSize: 14, weight: .bold)

    private static let rules: [Rule] = [
        // Headers (# to ######)
        Rule(
            pattern: try! NSRegularExpression(pattern: "^#{1,6}\\s.+$", options: .anchorsMatchLines),
            attributes: [
                .foregroundColor: NSColor.systemBlue,
                .font: boldFont
            ]
        ),
        // Bold (**text** or __text__)
        Rule(
            pattern: try! NSRegularExpression(pattern: "\\*\\*[^*]+\\*\\*|__[^_]+__"),
            attributes: [.font: boldFont]
        ),
        // Italic (*text* or _text_) - but not **
        Rule(
            pattern: try! NSRegularExpression(pattern: "(?<!\\*)\\*[^*]+\\*(?!\\*)|(?<!_)_[^_]+_(?!_)"),
            attributes: [.foregroundColor: NSColor.systemPurple]
        ),
        // Inline code `code`
        Rule(
            pattern: try! NSRegularExpression(pattern: "`[^`]+`"),
            attributes: [
                .foregroundColor: NSColor.systemOrange,
                .backgroundColor: NSColor.quaternaryLabelColor
            ]
        ),
        // Code blocks ```
        Rule(
            pattern: try! NSRegularExpression(pattern: "```[\\s\\S]*?```", options: []),
            attributes: [
                .foregroundColor: NSColor.systemOrange,
                .backgroundColor: NSColor.quaternaryLabelColor
            ]
        ),
        // Links [text](url)
        Rule(
            pattern: try! NSRegularExpression(pattern: "\\[([^\\]]+)\\]\\(([^)]+)\\)"),
            attributes: [.foregroundColor: NSColor.linkColor]
        ),
        // Images ![alt](url)
        Rule(
            pattern: try! NSRegularExpression(pattern: "!\\[([^\\]]*)\\]\\(([^)]+)\\)"),
            attributes: [.foregroundColor: NSColor.systemTeal]
        ),
        // Blockquotes
        Rule(
            pattern: try! NSRegularExpression(pattern: "^>\\s?.+$", options: .anchorsMatchLines),
            attributes: [.foregroundColor: NSColor.secondaryLabelColor]
        ),
        // Unordered list markers
        Rule(
            pattern: try! NSRegularExpression(pattern: "^\\s*[-*+]\\s", options: .anchorsMatchLines),
            attributes: [.foregroundColor: NSColor.systemGreen]
        ),
        // Ordered list markers
        Rule(
            pattern: try! NSRegularExpression(pattern: "^\\s*\\d+\\.\\s", options: .anchorsMatchLines),
            attributes: [.foregroundColor: NSColor.systemGreen]
        ),
        // Horizontal rules
        Rule(
            pattern: try! NSRegularExpression(pattern: "^[-*_]{3,}$", options: .anchorsMatchLines),
            attributes: [.foregroundColor: NSColor.separatorColor]
        )
    ]

    func highlight(_ textStorage: NSTextStorage, in range: NSRange, errors: [MarkdownError]) {
        let fullRange = NSRange(location: 0, length: textStorage.length)

        // Begin editing
        textStorage.beginEditing()

        // Reset to default attributes
        textStorage.setAttributes([
            .font: Self.baseFont,
            .foregroundColor: NSColor.textColor
        ], range: fullRange)

        // Apply syntax highlighting rules
        for rule in Self.rules {
            rule.pattern.enumerateMatches(in: textStorage.string, options: [], range: fullRange) { match, _, _ in
                guard let matchRange = match?.range else { return }
                textStorage.addAttributes(rule.attributes, range: matchRange)
            }
        }

        // Apply error highlighting
        for error in errors {
            if error.range.location + error.range.length <= textStorage.length {
                textStorage.addAttributes([
                    .underlineStyle: NSUnderlineStyle.single.rawValue,
                    .underlineColor: error.severity == .error ? NSColor.systemRed : NSColor.systemOrange,
                    .backgroundColor: error.severity == .error
                        ? NSColor.systemRed.withAlphaComponent(0.1)
                        : NSColor.systemOrange.withAlphaComponent(0.1)
                ], range: error.range)
            }
        }

        textStorage.endEditing()
    }
}
