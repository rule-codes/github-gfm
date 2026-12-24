public import CommonMark

extension GitHub.GFM.Table {
    public struct Start: CommonMark.Extension.Start {
        public init() {}
    }
}

extension GitHub.GFM.Table.Start {
    public func open(
        _ line: CommonMark.Extension.Line,
        after paragraph: CommonMark.Extension.Line,
        in place: CommonMark.Extension.Place
    ) -> CommonMark.Extension.Match<State>? {
        guard !paragraph.bytes.isEmpty, let alignments = GitHub.GFM.Table.alignments(line) else { return nil }
        let head = State.Row(paragraph)
        guard head.cells.count == alignments.count else { return nil }
        return CommonMark.Extension.Match(
            state: State(alignments: alignments, head: head),
            content: .text,
            paragraph: .taken
        )
    }

    public func read(_ line: CommonMark.Extension.Line, into state: inout State) -> CommonMark.Extension.Content {
        state.rows.append(State.Row(line))
        return .text
    }

    public func finish(
        _ state: State,
        blocks: CommonMark.Located<[CommonMark.Block]>,
        inlines: (CommonMark.Extension.Passage) -> CommonMark.Located<[CommonMark.Inline]>
    ) -> CommonMark.Located<CommonMark.Block> {
        var extents: [CommonMark.Extent] = []
        func row(_ row: State.Row) -> GitHub.GFM.Table.Row {
            let located = row.located(columns: state.alignments.count, inlines: inlines)
            if let extent = located.extent { extents.append(extent) }
            return located.row
        }
        let table = GitHub.GFM.Table(alignments: state.alignments, head: row(state.head), rows: state.rows.map(row))
        return CommonMark.Located(.extension(table), extents: extents)
    }
}

extension GitHub.GFM.Table.Start: Swift.Equatable {}
extension GitHub.GFM.Table.Start: Swift.Hashable {}
