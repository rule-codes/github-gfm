import CommonMark

extension GitHub.GFM.Autolink {
    struct Source {
        let markdown: String
        let parser: CommonMark.Parser
    }
}

extension GitHub.GFM.Autolink.Source {
    func extent(of part: GitHub.GFM.Autolink.Part, in text: CommonMark.Extent) -> CommonMark.Extent {
        var extent = parser.extent(of: part.range, of: text, in: markdown) ?? text
        if part.destination != nil { extent.children = [extent] }
        return extent
    }
}
