import SwiftUI
import AppKit

struct EditorView: NSViewRepresentable {
    @Binding var text: String
    @Binding var errors: [MarkdownError]

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder

        let textStorage = NSTextStorage()
        let layoutManager = NSLayoutManager()
        textStorage.addLayoutManager(layoutManager)

        let textContainer = NSTextContainer(containerSize: NSSize(
            width: scrollView.contentSize.width,
            height: CGFloat.greatestFiniteMagnitude
        ))
        textContainer.widthTracksTextView = true
        layoutManager.addTextContainer(textContainer)

        let textView = MarkdownTextView(frame: .zero, textContainer: textContainer)
        textView.minSize = NSSize(width: 0, height: scrollView.contentSize.height)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]

        textView.delegate = context.coordinator
        textView.string = text

        scrollView.documentView = textView

        context.coordinator.textView = textView
        context.coordinator.highlighter = SyntaxHighlighter()
        context.coordinator.validator = MarkdownValidator()

        // Initial highlighting
        DispatchQueue.main.async {
            context.coordinator.applyHighlighting()
            context.coordinator.validateMarkdown()
        }

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? MarkdownTextView else { return }

        // Avoid update loop - only update if external change
        if textView.string != text && !context.coordinator.isEditing {
            let selectedRanges = textView.selectedRanges
            textView.string = text
            textView.selectedRanges = selectedRanges

            context.coordinator.applyHighlighting()
            context.coordinator.validateMarkdown()
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, errors: $errors)
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var text: Binding<String>
        var errors: Binding<[MarkdownError]>
        var textView: MarkdownTextView?
        var highlighter: SyntaxHighlighter?
        var validator: MarkdownValidator?
        var isEditing = false
        private var debounceTask: Task<Void, Never>?

        init(text: Binding<String>, errors: Binding<[MarkdownError]>) {
            self.text = text
            self.errors = errors
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }

            isEditing = true
            text.wrappedValue = textView.string
            isEditing = false

            // Debounce highlighting and validation
            debounceTask?.cancel()
            debounceTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(150))
                guard !Task.isCancelled else { return }
                self.applyHighlighting()
                self.validateMarkdown()
            }
        }

        func applyHighlighting() {
            guard let textView = textView,
                  let highlighter = highlighter,
                  let textStorage = textView.textStorage else { return }

            let fullRange = NSRange(location: 0, length: textStorage.length)
            highlighter.highlight(textStorage, in: fullRange, errors: errors.wrappedValue)
        }

        func validateMarkdown() {
            guard let textView = textView,
                  let validator = validator else { return }

            let newErrors = validator.validate(textView.string)
            if newErrors != errors.wrappedValue {
                errors.wrappedValue = newErrors
                applyHighlighting() // Re-apply to show error highlights
            }
        }
    }
}
