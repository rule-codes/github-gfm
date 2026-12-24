public import ASCII
public import Cardinal
public import CommonMark

extension GitHub.GFM.Strikethrough {
    public struct Delimiter: CommonMark.Extension.Delimiter {
        public init() {}
    }
}

extension GitHub.GFM.Strikethrough.Delimiter {
    public var character: Byte { .ascii.tilde }

    public func accepts(run count: Cardinal) -> Bool {
        count <= 2
    }

    public func pairs(opener: Cardinal, closer: Cardinal) -> Cardinal? {
        opener == closer ? opener : nil
    }

    public func node(
        _ content: CommonMark.Located<[CommonMark.Inline]>,
        characters: Cardinal
    ) -> CommonMark.Located<CommonMark.Inline> {
        CommonMark.Located(.extension(GitHub.GFM.Strikethrough(content: content.value)), extents: content.extents)
    }
}

extension GitHub.GFM.Strikethrough.Delimiter: Swift.Equatable {}
extension GitHub.GFM.Strikethrough.Delimiter: Swift.Hashable {}
