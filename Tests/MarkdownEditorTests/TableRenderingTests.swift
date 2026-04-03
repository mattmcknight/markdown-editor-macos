import XCTest
@testable import MarkdownEditor

final class TableRenderingTests: XCTestCase {

    func testTableRendersWithHeaderAndRows() {
        let markdown = """
        | Name | Age |
        |------|-----|
        | Alice | 30 |
        | Bob | 25 |
        """

        let rendered = renderMarkdown(markdown)
        let text = rendered.string

        // Table should preserve column structure, not just concatenate cell text
        // With no visitTable implementation, cells get mashed together like "NameAgeAlice30Bob25"
        XCTAssertTrue(text.contains("Alice"), "Table cell content should be present")
        XCTAssertTrue(text.contains("Bob"), "Table cell content should be present")
        XCTAssertTrue(text.contains("Name"), "Table header should be present")

        // The key assertion: cells must be visually separated, not run together
        XCTAssertFalse(text.contains("NameAge"), "Table headers should not be concatenated without separation")
        XCTAssertFalse(text.contains("Alice30"), "Table cells should not be concatenated without separation")
    }

    func testTableRendersWithAlignment() {
        let markdown = """
        | Left | Center | Right |
        |:-----|:------:|------:|
        | a    | b      | c     |
        """

        let rendered = renderMarkdown(markdown)
        let text = rendered.string

        // Cells should be separated
        XCTAssertFalse(text.contains("LeftCenterRight"), "Header cells should be separated")
        XCTAssertFalse(text.contains("abc"), "Body cells should be concatenated without separation")
    }

    func testSingleRowTable() {
        let markdown = """
        | Key | Value |
        |-----|-------|
        | foo | bar   |
        """

        let rendered = renderMarkdown(markdown)
        let text = rendered.string

        XCTAssertFalse(text.contains("KeyValue"), "Header cells should be separated")
        XCTAssertFalse(text.contains("foobar"), "Body cells should be separated")
    }
}
