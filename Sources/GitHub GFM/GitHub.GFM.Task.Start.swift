import ASCII
public import CommonMark

extension GitHub.GFM.Task {
    public struct Start: CommonMark.Extension.Start {
        public init() {}
    }
}

extension GitHub.GFM.Task.Start {
    public func open(
        _ line: CommonMark.Extension.Line,
        after paragraph: CommonMark.Extension.Line,
        in place: CommonMark.Extension.Place
    ) -> CommonMark.Extension.Match<GitHub.GFM.Task>? {
        let line = line.bytes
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

    public func read(_ line: CommonMark.Extension.Line, into state: inout GitHub.GFM.Task) -> CommonMark.Extension.Content { .none }

    public func finish(
        _ state: GitHub.GFM.Task,
        blocks: CommonMark.Located<[CommonMark.Block]>,
        inlines: (CommonMark.Extension.Passage) -> CommonMark.Located<[CommonMark.Inline]>
    ) -> CommonMark.Located<CommonMark.Block> {
        CommonMark.Located(.extension(state))
    }
}

extension GitHub.GFM.Task.Start: Swift.Equatable {}
extension GitHub.GFM.Task.Start: Swift.Hashable {}
