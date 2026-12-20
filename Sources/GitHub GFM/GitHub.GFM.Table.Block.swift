import ASCII
import CommonMark

extension GitHub.GFM.Table {
    struct Block: CommonMark.Parser.Block {
        let alignments: [Alignment?]
        let head: [[Byte]]
        var rows: [[[Byte]]] = []

        init(alignments: [Alignment?], head: [[Byte]]) {
            self.alignments = alignments
            self.head = head
        }
    }
}

extension GitHub.GFM.Table.Block {
    var isContainer: Bool { false }
    var acceptsLines: Bool { true }
    var isInterruptible: Bool { true }

    mutating func `continue`(_ line: inout CommonMark.Parser.Line) -> CommonMark.Parser.Continuation {
        line.isBlank ? .unmatched : .matched
    }

    mutating func add(_ line: CommonMark.Parser.Line) {
        rows.append(GitHub.GFM.Table.cells(line.content))
    }

    func finish(
        _ blocks: [CommonMark.Block],
        inlines: (String) -> [CommonMark.Inline]
    ) -> CommonMark.Block {
        func row(_ cells: [[Byte]]) -> GitHub.GFM.Table.Row {
            var result: [[CommonMark.Inline]] = []
            result.reserveCapacity(alignments.count)
            for index in alignments.indices {
                result.append(index < cells.count ? inlines(String(decoding: cells[index], as: UTF8.self)) : [])
            }
            return GitHub.GFM.Table.Row(cells: result)
        }
        return .extension(GitHub.GFM.Table(alignments: alignments, head: row(head), rows: rows.map(row)))
    }
}
