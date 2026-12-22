public import ASCII
public import CommonMark

extension GitHub.GFM.Table {
    public struct Start: CommonMark.Extension.Start {
        public init() {}
    }
}

extension GitHub.GFM.Table.Start {
    public func open(
        _ line: Span<Byte>,
        after paragraph: Span<Byte>,
        in place: CommonMark.Extension.Place
    ) -> CommonMark.Extension.Match<State>? {
        guard !paragraph.isEmpty, let alignments = GitHub.GFM.Table.alignments(line) else { return nil }
        let head = GitHub.GFM.Table.cells(paragraph)
        guard head.count == alignments.count else { return nil }
        return CommonMark.Extension.Match(
            state: State(alignments: alignments, head: head),
            content: .text,
            paragraph: .taken
        )
    }

    public func read(_ line: Span<Byte>, into state: inout State) -> CommonMark.Extension.Content {
        state.rows.append(GitHub.GFM.Table.cells(line))
        return .text
    }

    public func finish(
        _ state: State,
        blocks: [CommonMark.Block],
        inlines: (String) -> [CommonMark.Inline]
    ) -> CommonMark.Block {
        func row(_ cells: [[Byte]]) -> GitHub.GFM.Table.Row {
            var result: [[CommonMark.Inline]] = []
            result.reserveCapacity(state.alignments.count)
            for index in state.alignments.indices {
                result.append(index < cells.count ? inlines(String(decoding: cells[index], as: UTF8.self)) : [])
            }
            return GitHub.GFM.Table.Row(cells: result)
        }
        return .extension(
            GitHub.GFM.Table(alignments: state.alignments, head: row(state.head), rows: state.rows.map(row))
        )
    }
}

extension GitHub.GFM.Table.Start: Swift.Equatable {}
extension GitHub.GFM.Table.Start: Swift.Hashable {}
