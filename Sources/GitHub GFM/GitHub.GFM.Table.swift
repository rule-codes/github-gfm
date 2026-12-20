public import CommonMark

extension GitHub.GFM {
    public struct Table: CommonMark.Block.Extension {
        public var alignments: [Alignment?]
        public var head: Row
        public var rows: [Row]

        public init(alignments: [Alignment?], head: Row, rows: [Row]) {
            self.alignments = alignments
            self.head = head
            self.rows = rows
        }
    }
}

extension GitHub.GFM.Table {
    var autolinked: Self {
        func row(_ row: Row) -> Row {
            Row(cells: row.cells.map(GitHub.GFM.autolinked))
        }
        return Self(alignments: alignments, head: row(head), rows: rows.map(row))
    }
}
