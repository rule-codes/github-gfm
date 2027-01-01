import ASCII
import CommonMark
import GitHub_GFM

enum HTML {}

extension HTML {
    static func serialized(_ blocks: [CommonMark.Block]) -> String {
        var output = ""
        write(blocks, isTight: false, into: &output)
        return output
    }

    static func newline(_ output: inout String) {
        if !output.isEmpty, output.last != "\n" {
            output += "\n"
        }
    }

    static func write(_ blocks: [CommonMark.Block], isTight: Bool, into output: inout String) {
        var task: GitHub.GFM.Task?
        for block in blocks {
            if case .extension(let marker as GitHub.GFM.Task) = block {
                task = marker
                continue
            }
            write(block, isTight: isTight, task: task, into: &output)
            task = nil
        }
        if let task {
            output += checkbox(task)
        }
    }

    static func checkbox(_ task: GitHub.GFM.Task) -> String {
        task.isChecked ? "<input checked=\"\" disabled=\"\" type=\"checkbox\"> " : "<input disabled=\"\" type=\"checkbox\"> "
    }

    static func write(_ block: CommonMark.Block, isTight: Bool, task: GitHub.GFM.Task?, into output: inout String) {
        switch block {
        case .paragraph(let content):
            if isTight {
                output += task.map(checkbox) ?? ""
                write(content, into: &output)
            } else {
                newline(&output)
                output += "<p>" + (task.map(checkbox) ?? "")
                write(content, into: &output)
                output += "</p>\n"
            }

        case .heading(let heading):
            newline(&output)
            output += "<h\(UInt(heading.level))>"
            write(heading.content, into: &output)
            output += "</h\(UInt(heading.level))>\n"

        case .thematicBreak:
            newline(&output)
            output += "<hr />\n"

        case .code(let code):
            newline(&output)
            let language = code.info?.split { $0 == " " || $0 == "\t" }.first
            output += "<pre><code" + (language.map { " class=\"language-\(escape(String($0)))\"" } ?? "") + ">"
            output += escape(code.text) + "</code></pre>\n"

        case .html(let html):
            newline(&output)
            output += html
            newline(&output)

        case .quote(let blocks):
            newline(&output)
            output += "<blockquote>\n"
            write(blocks, isTight: false, into: &output)
            newline(&output)
            output += "</blockquote>\n"

        case .list(let list):
            newline(&output)
            let name: String
            switch list.kind {
            case .bullet:
                name = "ul"
                output += "<ul>\n"

            case .ordered(let start):
                name = "ol"
                output += start == 1 ? "<ol>\n" : "<ol start=\"\(start)\">\n"
            }
            for item in list.items {
                newline(&output)
                output += "<li>"
                write(item.blocks, isTight: list.isTight, into: &output)
                output += "</li>\n"
            }
            newline(&output)
            output += "</\(name)>\n"

        case .extension(let table as GitHub.GFM.Table):
            newline(&output)
            output += "<table>\n<thead>\n"
            write(table.head, cell: "th", alignments: table.alignments, into: &output)
            output += "</thead>\n"
            if !table.rows.isEmpty {
                output += "<tbody>\n"
                for row in table.rows {
                    write(row, cell: "td", alignments: table.alignments, into: &output)
                }
                output += "</tbody>\n"
            }
            output += "</table>\n"

        case .extension:
            break
        }
    }

    static func write(
        _ row: GitHub.GFM.Table.Row,
        cell name: String,
        alignments: [GitHub.GFM.Table.Alignment?],
        into output: inout String
    ) {
        output += "<tr>\n"
        for (cell, alignment) in zip(row.cells, alignments) {
            output += "<" + name
            switch alignment {
            case .left: output += " align=\"left\""
            case .center: output += " align=\"center\""
            case .right: output += " align=\"right\""
            case nil: break
            }
            output += ">"
            write(cell, into: &output)
            output += "</" + name + ">\n"
        }
        output += "</tr>\n"
    }

    static func write(_ inlines: [CommonMark.Inline], isStrong: Bool = false, into output: inout String) {
        for inline in inlines {
            write(inline, isStrong: isStrong, into: &output)
        }
    }

    static func write(_ inline: CommonMark.Inline, isStrong: Bool, into output: inout String) {
        switch inline {
        case .text(let text):
            output += escape(text)

        case .code(let code):
            output += "<code>" + escape(code) + "</code>"

        case .emphasis(let content):
            output += "<em>"
            write(content, into: &output)
            output += "</em>"

        case .strong(let content):
            output += isStrong ? "" : "<strong>"
            write(content, isStrong: true, into: &output)
            output += isStrong ? "" : "</strong>"

        case .link(let link):
            output += "<a href=\"" + escape(href: link.destination) + "\""
            if let title = link.title { output += " title=\"" + escape(title) + "\"" }
            output += ">"
            write(link.content, into: &output)
            output += "</a>"

        case .image(let image):
            output += "<img src=\"" + escape(href: image.source) + "\" alt=\"" + escape(image.description.plainText) + "\""
            if let title = image.title { output += " title=\"" + escape(title) + "\"" }
            output += " />"

        case .html(let html):
            output += html

        case .softBreak:
            output += "\n"

        case .lineBreak:
            output += "<br />\n"

        case .extension(let strikethrough as GitHub.GFM.Strikethrough):
            output += "<del>"
            write(strikethrough.content, into: &output)
            output += "</del>"

        case .extension(let node):
            output += escape(node.plainText)
        }
    }
}

extension HTML {
    static func escape(_ text: String) -> String {
        var result = ""
        for character in text {
            switch character {
            case "&": result += "&amp;"
            case "<": result += "&lt;"
            case ">": result += "&gt;"
            case "\"": result += "&quot;"
            default: result.append(character)
            }
        }
        return result
    }

    static func escape(href: String) -> String {
        let safe = Set([Byte](utf8: "-_.+!*(),%#@?=;:/$~"))
        var result: [Byte] = []
        for byte in [Byte](utf8: href) {
            if ASCII.Classification.isAlphanumeric(byte.bitPattern) || safe.contains(byte) {
                result.append(byte)
            } else if byte == .ascii.ampersand {
                result.append(contentsOf: [Byte](utf8: "&amp;"))
            } else if byte == .ascii.apostrophe {
                result.append(contentsOf: [Byte](utf8: "&#x27;"))
            } else {
                result.append(.ascii.percentSign)
                for nibble in [byte.bitPattern >> 4, byte.bitPattern & 0x0F] {
                    if let digit = ASCII.Hexadecimal.code(nibble) { result.append(digit.byte) }
                }
            }
        }
        return String(decoding: result, as: UTF8.self)
    }
}
