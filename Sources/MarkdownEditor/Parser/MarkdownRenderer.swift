import Foundation
import Markdown
import AppKit

struct MarkdownRenderer: MarkupVisitor {
    typealias Result = NSAttributedString

    private let baseFont = NSFont.systemFont(ofSize: 14)
    private let monoFont = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
    private let boldFont = NSFont.boldSystemFont(ofSize: 14)
    private let textColor = NSColor.textColor
    private let codeBackground = NSColor.quaternaryLabelColor
    private let borderColor = NSColor.separatorColor

    // Table rendering state
    private var currentTable: NSTextTable?
    private var currentColumnCount: Int = 0
    private var currentRowIndex: Int = 0
    private var currentColumnAlignments: [Table.ColumnAlignment?] = []
    private var isHeaderRow: Bool = false

    mutating func defaultVisit(_ markup: Markup) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for child in markup.children {
            result.append(visit(child))
        }
        return result
    }

    mutating func visitDocument(_ document: Document) -> NSAttributedString {
        defaultVisit(document)
    }

    mutating func visitHeading(_ heading: Heading) -> NSAttributedString {
        let result = NSMutableAttributedString()

        let sizes: [CGFloat] = [0, 28, 24, 20, 18, 16, 14]
        let size = sizes[min(heading.level, 6)]
        let font = NSFont.systemFont(ofSize: size, weight: .bold)

        for child in heading.children {
            let childContent = visit(child)
            let mutable = NSMutableAttributedString(attributedString: childContent)
            mutable.addAttribute(.font, value: font, range: NSRange(location: 0, length: mutable.length))
            result.append(mutable)
        }

        result.append(NSAttributedString(string: "\n\n"))
        return result
    }

    mutating func visitParagraph(_ paragraph: Paragraph) -> NSAttributedString {
        let result = NSMutableAttributedString()
        result.append(defaultVisit(paragraph))
        result.append(NSAttributedString(string: "\n\n"))
        return result
    }

    mutating func visitText(_ text: Markdown.Text) -> NSAttributedString {
        NSAttributedString(string: text.string, attributes: [
            .font: baseFont,
            .foregroundColor: textColor
        ])
    }

    mutating func visitStrong(_ strong: Strong) -> NSAttributedString {
        let result = NSMutableAttributedString()

        for child in strong.children {
            let childContent = visit(child)
            let mutable = NSMutableAttributedString(attributedString: childContent)
            mutable.addAttribute(.font, value: boldFont, range: NSRange(location: 0, length: mutable.length))
            result.append(mutable)
        }

        return result
    }

    mutating func visitEmphasis(_ emphasis: Emphasis) -> NSAttributedString {
        let result = NSMutableAttributedString()

        let fontManager = NSFontManager.shared
        let italicFont = fontManager.convert(baseFont, toHaveTrait: .italicFontMask)

        for child in emphasis.children {
            let childContent = visit(child)
            let mutable = NSMutableAttributedString(attributedString: childContent)
            mutable.addAttribute(.font, value: italicFont, range: NSRange(location: 0, length: mutable.length))
            result.append(mutable)
        }

        return result
    }

    mutating func visitInlineCode(_ inlineCode: InlineCode) -> NSAttributedString {
        let result = NSMutableAttributedString(string: inlineCode.code, attributes: [
            .font: monoFont,
            .foregroundColor: textColor,
            .backgroundColor: codeBackground
        ])
        return result
    }

    mutating func visitCodeBlock(_ codeBlock: CodeBlock) -> NSAttributedString {
        let code = codeBlock.code
        let result = NSMutableAttributedString(string: code, attributes: [
            .font: monoFont,
            .foregroundColor: textColor,
            .backgroundColor: codeBackground
        ])
        result.append(NSAttributedString(string: "\n\n"))
        return result
    }

    mutating func visitLink(_ link: Markdown.Link) -> NSAttributedString {
        let result = NSMutableAttributedString()

        for child in link.children {
            result.append(visit(child))
        }

        let range = NSRange(location: 0, length: result.length)
        result.addAttribute(.foregroundColor, value: NSColor.linkColor, range: range)
        result.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range)

        if let destination = link.destination, let url = URL(string: destination) {
            result.addAttribute(.link, value: url, range: range)
        }

        return result
    }

    mutating func visitImage(_ image: Markdown.Image) -> NSAttributedString {
        let placeholder = "[Image: \(image.title ?? image.source ?? "unknown")]"
        return NSAttributedString(string: placeholder, attributes: [
            .font: baseFont,
            .foregroundColor: NSColor.secondaryLabelColor
        ])
    }

    mutating func visitUnorderedList(_ unorderedList: UnorderedList) -> NSAttributedString {
        let result = NSMutableAttributedString()

        for item in unorderedList.listItems {
            result.append(NSAttributedString(string: "  \u{2022} ", attributes: [
                .font: baseFont,
                .foregroundColor: textColor
            ]))
            result.append(visitListItem(item))
        }

        result.append(NSAttributedString(string: "\n"))
        return result
    }

    mutating func visitOrderedList(_ orderedList: OrderedList) -> NSAttributedString {
        let result = NSMutableAttributedString()

        for (index, item) in orderedList.listItems.enumerated() {
            result.append(NSAttributedString(string: "  \(index + 1). ", attributes: [
                .font: baseFont,
                .foregroundColor: textColor
            ]))
            result.append(visitListItem(item))
        }

        result.append(NSAttributedString(string: "\n"))
        return result
    }

    mutating func visitListItem(_ listItem: ListItem) -> NSAttributedString {
        let result = NSMutableAttributedString()

        for child in listItem.children {
            let content = visit(child)
            // Remove extra newlines from paragraphs in list items
            let trimmed = content.string.trimmingCharacters(in: .newlines)
            let mutable = NSMutableAttributedString(string: trimmed)
            if content.length > 0 {
                content.enumerateAttributes(in: NSRange(location: 0, length: min(content.length, trimmed.count)), options: []) { attrs, range, _ in
                    let adjustedRange = NSRange(location: range.location, length: min(range.length, mutable.length - range.location))
                    if adjustedRange.length > 0 {
                        mutable.addAttributes(attrs, range: adjustedRange)
                    }
                }
            }
            result.append(mutable)
        }

        result.append(NSAttributedString(string: "\n"))
        return result
    }

    mutating func visitBlockQuote(_ blockQuote: BlockQuote) -> NSAttributedString {
        let result = NSMutableAttributedString()

        let quoteColor = NSColor.secondaryLabelColor

        for child in blockQuote.children {
            let content = visit(child)
            let mutable = NSMutableAttributedString(string: "│ ")
            mutable.addAttribute(.foregroundColor, value: quoteColor, range: NSRange(location: 0, length: mutable.length))
            mutable.append(content)
            result.append(mutable)
        }

        return result
    }

    mutating func visitThematicBreak(_ thematicBreak: ThematicBreak) -> NSAttributedString {
        NSAttributedString(string: "\n─────────────────────\n\n", attributes: [
            .foregroundColor: NSColor.separatorColor
        ])
    }

    mutating func visitTable(_ table: Table) -> NSAttributedString {
        let textTable = NSTextTable()
        let columnCount = table.maxColumnCount
        textTable.numberOfColumns = columnCount
        textTable.collapsesBorders = true
        textTable.hidesEmptyCells = false

        currentTable = textTable
        currentColumnCount = columnCount
        currentColumnAlignments = table.columnAlignments
        currentRowIndex = 0

        let result = NSMutableAttributedString()
        result.append(visit(table.head))
        result.append(visit(table.body))
        result.append(NSAttributedString(string: "\n"))

        currentTable = nil
        currentColumnCount = 0
        currentColumnAlignments = []
        return result
    }

    mutating func visitTableHead(_ tableHead: Table.Head) -> NSAttributedString {
        isHeaderRow = true
        let result = renderTableRow(cells: Array(tableHead.children.compactMap { $0 as? Table.Cell }))
        isHeaderRow = false
        currentRowIndex += 1
        return result
    }

    mutating func visitTableBody(_ tableBody: Table.Body) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for child in tableBody.children {
            result.append(visit(child))
        }
        return result
    }

    mutating func visitTableRow(_ tableRow: Table.Row) -> NSAttributedString {
        let result = renderTableRow(cells: Array(tableRow.cells))
        currentRowIndex += 1
        return result
    }

    mutating func visitTableCell(_ tableCell: Table.Cell) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for child in tableCell.children {
            let content = visit(child)
            // Strip trailing paragraph newlines inside cells
            let trimmed = content.string.trimmingCharacters(in: .newlines)
            let mutable = NSMutableAttributedString(string: trimmed)
            if content.length > 0 {
                content.enumerateAttributes(in: NSRange(location: 0, length: min(content.length, trimmed.count)), options: []) { attrs, range, _ in
                    let adjustedRange = NSRange(location: range.location, length: min(range.length, mutable.length - range.location))
                    if adjustedRange.length > 0 {
                        mutable.addAttributes(attrs, range: adjustedRange)
                    }
                }
            }
            result.append(mutable)
        }
        return result
    }

    private mutating func renderTableRow(cells: [Table.Cell]) -> NSAttributedString {
        guard let textTable = currentTable else { return NSAttributedString() }

        let result = NSMutableAttributedString()

        for (colIndex, cell) in cells.enumerated() {
            let block = NSTextTableBlock(table: textTable, startingRow: currentRowIndex, rowSpan: 1, startingColumn: colIndex, columnSpan: 1)
            block.setWidth(0.5, type: .absoluteValueType, for: .border)
            block.setBorderColor(borderColor)
            block.setWidth(6.0, type: .absoluteValueType, for: .padding)
            // Divide table width equally among columns
            let columnPercent = currentColumnCount > 0 ? 100.0 / CGFloat(currentColumnCount) : 100.0
            block.setContentWidth(columnPercent, type: .percentageValueType)
            if isHeaderRow {
                block.backgroundColor = NSColor.quaternaryLabelColor
            }

            let cellContent = visit(cell)
            let cellString = NSMutableAttributedString(attributedString: cellContent)

            // Ensure there's at least a newline so the paragraph style takes effect
            if cellString.length == 0 {
                cellString.append(NSAttributedString(string: " "))
            }
            cellString.append(NSAttributedString(string: "\n"))

            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.textBlocks = [block]

            // Apply column alignment
            if colIndex < currentColumnAlignments.count, let alignment = currentColumnAlignments[colIndex] {
                switch alignment {
                case .left: paragraphStyle.alignment = .left
                case .center: paragraphStyle.alignment = .center
                case .right: paragraphStyle.alignment = .right
                }
            }

            let fullRange = NSRange(location: 0, length: cellString.length)
            cellString.addAttribute(.paragraphStyle, value: paragraphStyle, range: fullRange)

            if isHeaderRow {
                cellString.addAttribute(.font, value: boldFont, range: fullRange)
            }

            result.append(cellString)
        }

        return result
    }

    mutating func visitSoftBreak(_ softBreak: SoftBreak) -> NSAttributedString {
        NSAttributedString(string: " ")
    }

    mutating func visitLineBreak(_ lineBreak: LineBreak) -> NSAttributedString {
        NSAttributedString(string: "\n")
    }
}

// Helper function to parse and render markdown
func renderMarkdown(_ source: String) -> NSAttributedString {
    let document = Document(parsing: source)
    var renderer = MarkdownRenderer()
    return renderer.visit(document)
}
