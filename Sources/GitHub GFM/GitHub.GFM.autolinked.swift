public import CommonMark

extension GitHub.GFM {
    public static func autolinked(_ nodes: [CommonMark.Node]) -> [CommonMark.Node] {
        autolinked(CommonMark.Document(nodes), nil).nodes
    }

    public static func autolinked(_ inlines: [CommonMark.Inline]) -> [CommonMark.Inline] {
        autolinked(CommonMark.Located(inlines), nil).value
    }
}

extension GitHub.GFM {
    static func autolinked(_ document: CommonMark.Document, _ source: Autolink.Source?) -> CommonMark.Document {
        let nodes = document.nodes
        guard nodes.contains(where: isRewritten) else { return document }
        var result: [CommonMark.Node] = []
        result.reserveCapacity(nodes.count)
        var extents: [CommonMark.Extent] = []
        var open: [(index: Int, end: Int)] = []
        var linkEnds: [Int] = []
        for index in nodes.indices {
            while let last = open.last, last.end <= index {
                close(last.index, in: &result)
                open.removeLast()
            }
            while let last = linkEnds.last, last <= index {
                linkEnds.removeLast()
            }
            let node = nodes[index]
            var extent = index < document.extents.count ? document.extents[index] : nil
            switch node {
            case .text(let text) where linkEnds.isEmpty:
                if let parts = Autolink.parts(text) {
                    append(parts, extent, source, to: &result, &extents)
                    continue
                }
                result.append(node)

            case .inline(let strikethrough as Strikethrough) where linkEnds.isEmpty:
                let content = autolinked(CommonMark.Located(strikethrough.content, extents: extent?.children ?? []), source)
                result.append(.inline(Strikethrough(content: content.value)))
                extent?.children = content.extents

            case .block(let table as Table):
                let linked = table.autolinked(extent?.children ?? [], source)
                result.append(.block(linked.value))
                extent?.children = linked.extents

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
            if let extent { extents.append(extent) }
        }
        while let last = open.popLast() {
            close(last.index, in: &result)
        }
        return CommonMark.Document(result, extents: extents, lines: document.lines) ?? CommonMark.Document(result)
    }

    static func append(
        _ parts: [Autolink.Part],
        _ text: CommonMark.Extent?,
        _ source: Autolink.Source?,
        to nodes: inout [CommonMark.Node],
        _ extents: inout [CommonMark.Extent]
    ) {
        for part in parts {
            let extent = text.flatMap { source?.extent(of: part, in: $0) }
            if let destination = part.destination {
                nodes.append(.link(destination: destination, title: nil, end: nodes.count + 2))
                if let extent { extents.append(CommonMark.Extent(extent.range)) }
            }
            nodes.append(.text(part.text))
            if let extent { extents.append(CommonMark.Extent(extent.range)) }
        }
    }

    static func autolinked(
        _ inlines: CommonMark.Located<[CommonMark.Inline]>,
        _ source: Autolink.Source?
    ) -> CommonMark.Located<[CommonMark.Inline]> {
        var result = CommonMark.Located<[CommonMark.Inline]>([])
        result.value.reserveCapacity(inlines.value.count)
        for index in inlines.value.indices {
            let inline = inlines.value[index]
            var extent = index < inlines.extents.count ? inlines.extents[index] : nil
            func content(_ content: [CommonMark.Inline]) -> [CommonMark.Inline] {
                let linked = autolinked(CommonMark.Located(content, extents: extent?.children ?? []), source)
                extent?.children = linked.extents
                return linked.value
            }
            switch inline {
            case .text(let text):
                if let parts = Autolink.parts(text) {
                    for part in parts {
                        result.value.append(part.inline)
                        if let extent = extent.flatMap({ source?.extent(of: part, in: $0) }) { result.extents.append(extent) }
                    }
                    continue
                }
                result.value.append(inline)

            case .emphasis(let inner):
                result.value.append(.emphasis(content(inner)))

            case .strong(let inner):
                result.value.append(.strong(content(inner)))

            case .extension(let strikethrough as Strikethrough):
                result.value.append(.extension(Strikethrough(content: content(strikethrough.content))))

            default:
                result.value.append(inline)
            }
            if let extent { result.extents.append(extent) }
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

    static func close(_ index: Int, in nodes: inout [CommonMark.Node]) {
        guard index >= 0, index < nodes.count else { return }
        nodes[index] = closed(nodes[index], at: nodes.count)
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
