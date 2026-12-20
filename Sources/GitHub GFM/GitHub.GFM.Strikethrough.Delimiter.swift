public import ASCII
public import CommonMark

extension GitHub.GFM.Strikethrough {
    public struct Delimiter: CommonMark.Parser.Delimiter {
        public init() {}
    }
}

extension GitHub.GFM.Strikethrough.Delimiter {
    public var character: Byte { .ascii.tilde }

    public func accepts(run count: Int) -> Bool {
        count <= 2
    }

    public func pairs(opener: Int, closer: Int) -> Int? {
        opener == closer ? opener : nil
    }

    public func node(_ content: [CommonMark.Inline], characters: Int) -> CommonMark.Inline {
        .extension(GitHub.GFM.Strikethrough(content: content))
    }
}
