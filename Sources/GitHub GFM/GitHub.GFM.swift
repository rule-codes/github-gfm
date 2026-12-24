public import CommonMark

extension GitHub {
    public enum GFM {}
}

extension GitHub.GFM {
    public static let starts: [any CommonMark.Extension.Start] = [Table.Start(), Task.Start()]

    public static let delimiters: [any CommonMark.Extension.Delimiter] = [Strikethrough.Delimiter()]

    public static var parser: CommonMark.Parser {
        var parser = CommonMark.Parser()
        parser.starts = starts
        parser.delimiters = delimiters
        return parser
    }

    public static func document(_ markdown: String, parser: CommonMark.Parser = parser) -> CommonMark.Document {
        CommonMark.Document(autolinked(parser.parse(markdown)))
    }

    public static func located(_ markdown: String, parser: CommonMark.Parser = parser) -> CommonMark.Document {
        autolinked(parser.located(markdown), Autolink.Source(markdown: markdown, parser: parser))
    }
}
