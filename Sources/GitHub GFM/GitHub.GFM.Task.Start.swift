public import ASCII
public import CommonMark

extension GitHub.GFM.Task {
    public struct Start: CommonMark.Extension.Start {
        public init() {}
    }
}

extension GitHub.GFM.Task.Start {
    public func open(
        _ line: Span<Byte>,
        after paragraph: Span<Byte>,
        in place: CommonMark.Extension.Place
    ) -> CommonMark.Extension.Match<GitHub.GFM.Task>? {
        guard place == .item(isEmpty: true), line.count >= 3, line[0] == .ascii.leftSquareBracket,
            line[2] == .ascii.rightSquareBracket,
            line.count == 3 || GitHub.GFM.Table.isWhitespace(line[3])
        else { return nil }
        let isChecked: Bool
        switch line[1] {
        case .ascii.space, .ascii.tab: isChecked = false
        case .ascii.x, .ascii.X: isChecked = true
        default: return nil
        }
        return CommonMark.Extension.Match(state: GitHub.GFM.Task(isChecked: isChecked), content: .none, length: 3)
    }

    public func read(_ line: Span<Byte>, into state: inout GitHub.GFM.Task) -> CommonMark.Extension.Content { .none }

    public func finish(
        _ state: GitHub.GFM.Task,
        blocks: [CommonMark.Block],
        inlines: (String) -> [CommonMark.Inline]
    ) -> CommonMark.Block {
        .extension(state)
    }
}

extension GitHub.GFM.Task.Start: Swift.Equatable {}
extension GitHub.GFM.Task.Start: Swift.Hashable {}
