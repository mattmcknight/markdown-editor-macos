import SwiftUI

struct AppCommands: Commands {
    var body: some Commands {
        CommandGroup(after: .textFormatting) {
            Button("Bold") {
                NotificationCenter.default.post(name: .formatBold, object: nil)
            }
            .keyboardShortcut("b", modifiers: .command)

            Button("Italic") {
                NotificationCenter.default.post(name: .formatItalic, object: nil)
            }
            .keyboardShortcut("i", modifiers: .command)

            Divider()

            Button("Insert Link...") {
                NotificationCenter.default.post(name: .insertLink, object: nil)
            }
            .keyboardShortcut("k", modifiers: .command)

            Button("Insert Code Block") {
                NotificationCenter.default.post(name: .insertCodeBlock, object: nil)
            }
            .keyboardShortcut("k", modifiers: [.command, .shift])
        }
    }
}

extension Notification.Name {
    static let formatBold = Notification.Name("formatBold")
    static let formatItalic = Notification.Name("formatItalic")
    static let insertLink = Notification.Name("insertLink")
    static let insertCodeBlock = Notification.Name("insertCodeBlock")
}
