public import CommonMark

extension GitHub.GFM {
    public static func autolinked(_ nodes: [CommonMark.Node]) -> [CommonMark.Node] {
        guard nodes.contains(where: isRewritten) else { return nodes }
        var result: [CommonMark.Node] = []
        result.reserveCapacity(nodes.count)
        var open: [(index: Int, end: Int)] = []
        var linkEnds: [Int] = []
        for index in nodes.indices {
            while let last = open.last, last.end <= index {
                result[last.index] = closed(result[last.index], at: result.count)
                open.removeLast()
            }
            while let last = linkEnds.last, last <= index {
                linkEnds.removeLast()
            }
            let node = nodes[index]
            switch node {
            case .text(let text) where linkEnds.isEmpty:
                guard let inlines = Autolink.inlines(text) else {
                    result.append(node)
                    continue
                }
                for inline in inlines {
                    switch inline {
                    case .link(let link):
                        let opened = result.count
                        result.append(.link(destination: link.destination, title: nil, end: 0))
                        result.append(.text(link.content.plainText))
                        result[opened] = closed(result[opened], at: result.count)

                    default:
                        result.append(.text(inline.plainText))
                    }
                }

            case .inline(let strikethrough as Strikethrough) where linkEnds.isEmpty:
                result.append(.inline(Strikethrough(content: autolinked(strikethrough.content))))

            case .block(let table as Table):
                result.append(.block(table.autolinked))

            default:
                if let end = end(of: node) {
                    open.append((result.count, end))
                    switch node {
                    case .link, .image: linkEnds.append(end)
                    default: break
                    }
                }
                result.append(node)
            }
        }
        while let last = open.popLast() {
            result[last.index] = closed(result[last.index], at: result.count)
        }
        return result
    }

    public static func autolinked(_ inlines: [CommonMark.Inline]) -> [CommonMark.Inline] {
        var result: [CommonMark.Inline] = []
        result.reserveCapacity(inlines.count)
        for inline in inlines {
            switch inline {
            case .text(let text):
                result.append(contentsOf: Autolink.inlines(text) ?? [inline])

            case .emphasis(let content):
                result.append(.emphasis(autolinked(content)))

            case .strong(let content):
                result.append(.strong(autolinked(content)))

            case .extension(let strikethrough as Strikethrough):
                result.append(.extension(Strikethrough(content: autolinked(strikethrough.content))))

            default:
                result.append(inline)
            }
        }
        return result
    }
}

extension GitHub.GFM {
    static func isRewritten(_ node: CommonMark.Node) -> Bool {
        switch node {
        case .text(let text): Autolink.isLinked(text)
        case .inline(let node): node is Strikethrough
        case .block(let node): node is Table
        default: false
        }
    }

    static func end(of node: CommonMark.Node) -> Int? {
        switch node {
        case .paragraph(let end), .heading(_, let end), .quote(let end), .list(_, _, let end), .item(let end),
            .emphasis(let end), .strong(let end), .link(_, _, let end), .image(_, _, let end):
            end

        default:
            nil
        }
    }

    static func closed(_ node: CommonMark.Node, at end: Int) -> CommonMark.Node {
        switch node {
        case .paragraph: .paragraph(end: end)
        case .heading(let level, _): .heading(level: level, end: end)
        case .quote: .quote(end: end)
        case .list(let kind, let isTight, _): .list(kind: kind, isTight: isTight, end: end)
        case .item: .item(end: end)
        case .emphasis: .emphasis(end: end)
        case .strong: .strong(end: end)
        case .link(let destination, let title, _): .link(destination: destination, title: title, end: end)
        case .image(let source, let title, _): .image(source: source, title: title, end: end)
        default: node
        }
    }
}
