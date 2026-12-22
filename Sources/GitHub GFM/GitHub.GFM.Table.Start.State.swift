import ASCII

extension GitHub.GFM.Table.Start {
    public struct State: Sendable {
        let alignments: [GitHub.GFM.Table.Alignment?]
        let head: [[Byte]]
        var rows: [[[Byte]]] = []

        init(alignments: [GitHub.GFM.Table.Alignment?], head: [[Byte]]) {
            self.alignments = alignments
            self.head = head
        }
    }
}
