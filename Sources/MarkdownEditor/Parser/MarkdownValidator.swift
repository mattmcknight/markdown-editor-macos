import Foundation

struct MarkdownValidator {
    func validate(_ text: String) -> [MarkdownError] {
        var errors: [MarkdownError] = []
        let nsString = text as NSString

        // Check for unclosed code fences
        errors.append(contentsOf: checkUnclosedCodeFences(in: text, nsString: nsString))

        // Check for unclosed inline code
        errors.append(contentsOf: checkUnclosedInlineCode(in: text, nsString: nsString))

        // Check for broken links
        errors.append(contentsOf: checkBrokenLinks(in: text, nsString: nsString))

        // Check for unclosed emphasis (basic check)
        errors.append(contentsOf: checkUnclosedEmphasis(in: text, nsString: nsString))

        return errors
    }

    private func checkUnclosedCodeFences(in text: String, nsString: NSString) -> [MarkdownError] {
        var errors: [MarkdownError] = []
        let pattern = try! NSRegularExpression(pattern: "^```", options: .anchorsMatchLines)
        let matches = pattern.matches(in: text, range: NSRange(location: 0, length: nsString.length))

        if matches.count % 2 != 0 {
            // Odd number of fences - the last one is unclosed
            if let lastMatch = matches.last {
                errors.append(MarkdownError(
                    range: lastMatch.range,
                    message: "Unclosed code fence",
                    severity: .error
                ))
            }
        }

        return errors
    }

    private func checkUnclosedInlineCode(in text: String, nsString: NSString) -> [MarkdownError] {
        var errors: [MarkdownError] = []

        // Process line by line to avoid false positives across lines
        let lines = text.components(separatedBy: .newlines)
        var currentOffset = 0

        for line in lines {
            let lineLength = (line as NSString).length

            // Skip if line is part of a code fence
            if line.hasPrefix("```") {
                currentOffset += lineLength + 1
                continue
            }

            // Count backticks not in code blocks
            var backtickCount = 0
            var lastBacktickIndex = 0

            for (index, char) in line.enumerated() {
                if char == "`" {
                    backtickCount += 1
                    lastBacktickIndex = index
                }
            }

            // If odd number of single backticks, there's an unclosed inline code
            if backtickCount % 2 != 0 {
                let range = NSRange(location: currentOffset + lastBacktickIndex, length: 1)
                errors.append(MarkdownError(
                    range: range,
                    message: "Unclosed inline code",
                    severity: .warning
                ))
            }

            currentOffset += lineLength + 1 // +1 for newline
        }

        return errors
    }

    private func checkBrokenLinks(in text: String, nsString: NSString) -> [MarkdownError] {
        var errors: [MarkdownError] = []

        // Pattern for incomplete links: [text] not followed by ( or [text]( without closing )
        // First, find [text] patterns
        let bracketPattern = try! NSRegularExpression(pattern: "\\[([^\\]]+)\\](?!\\(|\\[)", options: [])
        let bracketMatches = bracketPattern.matches(in: text, range: NSRange(location: 0, length: nsString.length))

        for match in bracketMatches {
            // Check if this might be a reference-style link definition
            let lineRange = nsString.lineRange(for: match.range)
            let line = nsString.substring(with: lineRange)

            // Skip if it's a reference definition like [ref]: url
            if !line.contains("]:") {
                errors.append(MarkdownError(
                    range: match.range,
                    message: "Link text without URL - missing (url)",
                    severity: .warning
                ))
            }
        }

        // Check for [text]( without closing )
        let incompletePattern = try! NSRegularExpression(pattern: "\\[([^\\]]+)\\]\\([^)]*$", options: .anchorsMatchLines)
        let incompleteMatches = incompletePattern.matches(in: text, range: NSRange(location: 0, length: nsString.length))

        for match in incompleteMatches {
            errors.append(MarkdownError(
                range: match.range,
                message: "Incomplete link - missing closing parenthesis",
                severity: .error
            ))
        }

        return errors
    }

    private func checkUnclosedEmphasis(in text: String, nsString: NSString) -> [MarkdownError] {
        var errors: [MarkdownError] = []

        // Check for lines with odd number of unescaped * or _ (very basic check)
        let lines = text.components(separatedBy: .newlines)
        var currentOffset = 0

        for line in lines {
            let lineLength = (line as NSString).length

            // Skip code lines
            if line.hasPrefix("```") || line.hasPrefix("    ") || line.hasPrefix("\t") {
                currentOffset += lineLength + 1
                continue
            }

            // Remove inline code spans before counting
            let withoutCode = line.replacingOccurrences(of: "`[^`]+`", with: "", options: .regularExpression)

            // Count standalone asterisks and underscores (simplified)
            // This is a basic heuristic - markdown is complex
            let singleAsterisks = countUnpairedMarkers(in: withoutCode, marker: "*")
            let singleUnderscores = countUnpairedMarkers(in: withoutCode, marker: "_")

            if singleAsterisks > 0 {
                // Find first unpaired asterisk
                if let range = findFirstUnpairedMarker(in: line, marker: "*", offset: currentOffset, nsString: nsString) {
                    errors.append(MarkdownError(
                        range: range,
                        message: "Possibly unclosed emphasis (*)",
                        severity: .warning
                    ))
                }
            }

            if singleUnderscores > 0 {
                if let range = findFirstUnpairedMarker(in: line, marker: "_", offset: currentOffset, nsString: nsString) {
                    errors.append(MarkdownError(
                        range: range,
                        message: "Possibly unclosed emphasis (_)",
                        severity: .warning
                    ))
                }
            }

            currentOffset += lineLength + 1
        }

        return errors
    }

    private func countUnpairedMarkers(in text: String, marker: Character) -> Int {
        var count = 0
        var i = text.startIndex

        while i < text.endIndex {
            if text[i] == marker {
                // Check if it's a double marker
                let next = text.index(after: i)
                if next < text.endIndex && text[next] == marker {
                    // Skip double markers (bold)
                    i = text.index(after: next)
                    continue
                }
                count += 1
            }
            i = text.index(after: i)
        }

        return count % 2 // Return 1 if odd (unpaired), 0 if even
    }

    private func findFirstUnpairedMarker(in line: String, marker: String, offset: Int, nsString: NSString) -> NSRange? {
        var inEmphasis = false
        var markerStart = 0

        for (index, char) in line.enumerated() {
            if String(char) == marker {
                // Check for double marker
                if index + 1 < line.count {
                    let nextIndex = line.index(line.startIndex, offsetBy: index + 1)
                    if String(line[nextIndex]) == marker {
                        continue // Skip double markers
                    }
                }

                if !inEmphasis {
                    inEmphasis = true
                    markerStart = index
                } else {
                    inEmphasis = false
                }
            }
        }

        if inEmphasis {
            return NSRange(location: offset + markerStart, length: 1)
        }

        return nil
    }
}
