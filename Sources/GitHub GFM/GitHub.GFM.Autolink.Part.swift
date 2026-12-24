import CommonMark

extension GitHub.GFM.Autolink {
    struct Part {
        let range: Range<Int>
        let text: String
        var destination: String?
    }
}

extension GitHub.GFM.Autolink.Part {
    var inline: CommonMark.Inline {
        guard let destination else { return .text(text) }
        return .link(.init(destination: destination, title: nil, content: [.text(text)]))
    }
}
