import CommonMark

extension GitHub.GFM.Task {
    struct Block: CommonMark.Parser.Block {
        let isChecked: Bool
    }
}

extension GitHub.GFM.Task.Block {
    var isContainer: Bool { false }
    var acceptsLines: Bool { false }
    var isInterruptible: Bool { false }

    mutating func `continue`(_ line: inout CommonMark.Parser.Line) -> CommonMark.Parser.Continuation {
        .unmatched
    }

    mutating func add(_ line: CommonMark.Parser.Line) {}

    func finish(
        _ blocks: [CommonMark.Block],
        inlines: (String) -> [CommonMark.Inline]
    ) -> CommonMark.Block {
        .extension(GitHub.GFM.Task(isChecked: isChecked))
    }
}
