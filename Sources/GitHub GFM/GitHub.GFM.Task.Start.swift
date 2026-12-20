import ASCII
import Cardinal
public import CommonMark

extension GitHub.GFM.Task {
    public struct Start: CommonMark.Parser.Start {
        public init() {}
    }
}

extension GitHub.GFM.Task.Start {
    public func start(
        _ line: inout CommonMark.Parser.Line,
        in container: CommonMark.Parser.Container
    ) -> CommonMark.Parser.Opening? {
        guard container.kind == .item, container.isEmpty, !line.isIndented else { return nil }
        let content = line.content
        let start = content.startIndex
        guard content.count >= 4, content[start] == .ascii.leftSquareBracket,
            content[start + 2] == .ascii.rightSquareBracket,
            GitHub.GFM.Table.isWhitespace(content[start + 3])
        else { return nil }
        let isChecked: Bool
        switch content[start + 1] {
        case .ascii.space, .ascii.tab: isChecked = false
        case .ascii.x, .ascii.X: isChecked = true
        default: return nil
        }
        line.advance(by: Cardinal(UInt(start + 3 - line.offset)), in: .bytes)
        return CommonMark.Parser.Opening(block: GitHub.GFM.Task.Block(isChecked: isChecked))
    }
}
