import XCTest
@testable import MarkdownEditor

final class AppDelegateTests: XCTestCase {

    func testShouldNotOpenUntitledFileWhenOpeningExistingDocument() {
        // When a user double-clicks a .md file in Finder, macOS launches the app
        // and calls applicationShouldOpenUntitledFile. If this returns true,
        // an empty document opens ON TOP of the file the user actually wanted.
        //
        // The correct behavior: return false so only the requested file opens.
        let delegate = AppDelegate()
        let result = delegate.applicationShouldOpenUntitledFile(NSApplication.shared)
        XCTAssertFalse(result, "applicationShouldOpenUntitledFile should return false to prevent empty documents when opening files from Finder")
    }
}
