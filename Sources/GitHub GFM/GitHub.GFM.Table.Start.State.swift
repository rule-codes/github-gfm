import CommonMark

extension GitHub.GFM.Table.Start {
    public struct State: Sendable {
        let alignments: [GitHub.GFM.Table.Alignment?]
        let head: Row
        var rows: [Row] = []

        init(alignments: [GitHub.GFM.Table.Alignment?], head: Row) {
            self.alignments = alignments
            self.head = head
        }
    }
}

extension GitHub.GFM.Table.Start.State: Swift.Equatable {}
extension GitHub.GFM.Table.Start.State: Swift.Hashable {}
