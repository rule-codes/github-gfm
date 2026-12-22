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

    public func node(_ content: [CommonMark.Inline], characters: Cardinal) -> CommonMark.Inline {
        .extension(GitHub.GFM.Strikethrough(content: content))
    }
}

extension GitHub.GFM.Strikethrough.Delimiter: Swift.Equatable {}
extension GitHub.GFM.Strikethrough.Delimiter: Swift.Hashable {}
