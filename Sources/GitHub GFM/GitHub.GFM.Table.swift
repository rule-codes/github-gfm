public import CommonMark
import Standard_Library_Extensions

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
    func autolinked(_ extents: [CommonMark.Extent], _ source: GitHub.GFM.Autolink.Source?) -> CommonMark.Located<Self> {
        var extents = extents
        func row(_ row: Row, _ index: Int) -> Row {
            var row = row
            var cells = extents.element(at: index)?.children ?? []
            for cell in row.cells.indices {
                let children = cells.element(at: cell)?.children ?? []
                let linked = GitHub.GFM.autolinked(CommonMark.Located(row.cells[cell], extents: children), source)
                row.cells[cell] = linked.value
                if cell < cells.count { cells[cell].children = linked.extents }
            }
            if index >= 0, index < extents.count { extents[index].children = cells }
            return row
        }
        var table = self
        table.head = row(head, 0)
        for index in table.rows.indices {
            table.rows[index] = row(table.rows[index], index + 1)
        }
        return CommonMark.Located(table, extents: extents)
    }
}
