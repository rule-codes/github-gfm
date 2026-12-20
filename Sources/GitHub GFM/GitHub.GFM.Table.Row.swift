public import CommonMark

extension GitHub.GFM.Table {
    public struct Row: Sendable {
        public var cells: [[CommonMark.Inline]]

        public init(cells: [[CommonMark.Inline]]) {
            self.cells = cells
        }
    }
}
