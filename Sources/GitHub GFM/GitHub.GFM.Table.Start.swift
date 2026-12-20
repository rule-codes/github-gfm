import ASCII
public import CommonMark

extension GitHub.GFM.Table {
    public struct Start: CommonMark.Parser.Start {
        public init() {}
    }
}

extension GitHub.GFM.Table.Start {
    public func start(
        _ line: inout CommonMark.Parser.Line,
        in container: CommonMark.Parser.Container
    ) -> CommonMark.Parser.Opening? {
        guard container.kind == .paragraph, !line.isIndented,
            let alignments = GitHub.GFM.Table.alignments(line.content)
        else { return nil }
        var end = container.paragraph.endIndex
        while end > container.paragraph.startIndex, GitHub.GFM.Table.isLineEnd(container.paragraph[end - 1]) {
            end -= 1
        }
        var start = end
        while start > container.paragraph.startIndex, container.paragraph[start - 1] != .ascii.lf {
            start -= 1
        }
        let head = GitHub.GFM.Table.cells(container.paragraph[start..<end])
        guard head.count == alignments.count else { return nil }
        line.advanceToEnd()
        return CommonMark.Parser.Opening(
            block: GitHub.GFM.Table.Block(alignments: alignments, head: head),
            takesLastParagraphLine: true
        )
    }
}
