import ASCII
import CommonMark

extension GitHub.GFM.Table.Start.State {
    struct Row: Sendable, Hashable {
        var cells: [CommonMark.Extension.Passage]
        var extent: CommonMark.Extent?
        var end: CommonMark.Extent?

        init(_ line: CommonMark.Extension.Line) {
            let row = GitHub.GFM.Table.row(line.bytes)
            cells = GitHub.GFM.Table.cells(line)
            extent = line.range(of: row).map { CommonMark.Extent($0) }
            end = line.range(of: row.upperBound..<row.upperBound).map { CommonMark.Extent($0) }
        }
    }
}

extension GitHub.GFM.Table.Start.State.Row {
    func located(
        columns: Int,
        inlines: (CommonMark.Extension.Passage) -> CommonMark.Located<[CommonMark.Inline]>
    ) -> (row: GitHub.GFM.Table.Row, extent: CommonMark.Extent?) {
        var result: [[CommonMark.Inline]] = []
        result.reserveCapacity(columns)
        var extent = extent
        for index in 0..<columns {
            guard index < cells.count else {
                result.append([])
                if let end { extent?.children.append(end) }
                continue
            }
            let content = inlines(cells[index])
            result.append(content.value)
            if let range = cells[index].range {
                extent?.children.append(CommonMark.Extent(range, children: content.extents))
            }
        }
        return (GitHub.GFM.Table.Row(cells: result), extent)
    }
}
