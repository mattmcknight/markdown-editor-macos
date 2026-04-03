import Foundation

struct MarkdownError: Identifiable, Equatable {
    let id = UUID()
    let range: NSRange
    let message: String
    let severity: Severity

    enum Severity {
        case warning
        case error
    }
}
