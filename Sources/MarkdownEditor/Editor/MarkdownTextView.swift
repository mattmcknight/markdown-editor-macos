import AppKit

class MarkdownTextView: NSTextView {
    var onTextChange: ((String) -> Void)?

    override init(frame frameRect: NSRect, textContainer container: NSTextContainer?) {
        super.init(frame: frameRect, textContainer: container)
        setupTextView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupTextView()
    }

    private func setupTextView() {
        font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        textColor = .textColor
        backgroundColor = .textBackgroundColor

        isAutomaticQuoteSubstitutionEnabled = false
        isAutomaticDashSubstitutionEnabled = false
        isAutomaticTextReplacementEnabled = false
        isAutomaticSpellingCorrectionEnabled = false

        allowsUndo = true
        isRichText = false

        textContainerInset = NSSize(width: 16, height: 16)

        if let textContainer = textContainer {
            textContainer.widthTracksTextView = true
            textContainer.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        }

        setupNotifications()
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFormatBold),
            name: .formatBold,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFormatItalic),
            name: .formatItalic,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInsertLink),
            name: .insertLink,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInsertCodeBlock),
            name: .insertCodeBlock,
            object: nil
        )
    }

    @objc private func handleFormatBold() {
        wrapSelection(with: "**")
    }

    @objc private func handleFormatItalic() {
        wrapSelection(with: "*")
    }

    @objc private func handleInsertLink() {
        let selectedRange = selectedRange()
        let selectedText = (string as NSString).substring(with: selectedRange)

        if selectedText.isEmpty {
            insertText("[link text](url)", replacementRange: selectedRange)
        } else {
            insertText("[\(selectedText)](url)", replacementRange: selectedRange)
        }
    }

    @objc private func handleInsertCodeBlock() {
        let selectedRange = selectedRange()
        let selectedText = (string as NSString).substring(with: selectedRange)

        if selectedText.isEmpty {
            insertText("```\ncode here\n```", replacementRange: selectedRange)
        } else {
            insertText("```\n\(selectedText)\n```", replacementRange: selectedRange)
        }
    }

    private func wrapSelection(with wrapper: String) {
        let selectedRange = selectedRange()
        let selectedText = (string as NSString).substring(with: selectedRange)
        let newText = "\(wrapper)\(selectedText)\(wrapper)"
        insertText(newText, replacementRange: selectedRange)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
