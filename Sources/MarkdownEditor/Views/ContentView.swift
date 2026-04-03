import SwiftUI

struct ContentView: View {
    @Binding var document: MarkdownDocument
    @State private var showPreview = true
    @State private var errors: [MarkdownError] = []

    var body: some View {
        HSplitView {
            EditorView(text: $document.text, errors: $errors)
                .frame(minWidth: 300)

            if showPreview {
                PreviewView(markdown: document.text)
                    .frame(minWidth: 300)
            }
        }
        .toolbar {
            ToolbarItemGroup {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showPreview.toggle()
                    }
                } label: {
                    Image(systemName: showPreview ? "rectangle.righthalf.filled" : "rectangle.split.2x1")
                }
                .help(showPreview ? "Hide Preview" : "Show Preview")

                if !errors.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("\(errors.count)")
                            .font(.caption)
                    }
                    .help("\(errors.count) syntax issue\(errors.count == 1 ? "" : "s")")
                }
            }
        }
        .navigationSubtitle(statusText)
    }

    private var statusText: String {
        let wordCount = document.text.split { $0.isWhitespace || $0.isNewline }.count
        let charCount = document.text.count
        return "\(wordCount) words, \(charCount) characters"
    }
}
