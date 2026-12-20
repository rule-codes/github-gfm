public import CommonMark

extension GitHub.GFM {
    public struct Task: CommonMark.Block.Extension, Equatable {
        public var isChecked: Bool

        public init(isChecked: Bool) {
            self.isChecked = isChecked
        }
    }
}
