public import CommonMark

extension GitHub.GFM {
    public struct Strikethrough: CommonMark.Inline.Extension {
        public var content: [CommonMark.Inline]

        public init(content: [CommonMark.Inline]) {
            self.content = content
        }
    }
}

extension GitHub.GFM.Strikethrough {
    public var plainText: String { content.plainText }
}
