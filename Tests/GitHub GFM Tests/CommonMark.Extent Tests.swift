import CommonMark
import GitHub_GFM
import Testing
import Text

@Suite
struct `CommonMark.Extent Tests` {
    static func texts(_ extents: [CommonMark.Extent], _ source: String) -> [String] {
        extents.map { $0.text(in: source) }
    }

    @Test(arguments: Specification.examples)
    func `every range of GFM lies in its parent and after its sibling`(_ example: Example) {
        for source in [example.markdown, example.markdown.replacing("\n", with: "\r\n")] {
            let document = GitHub.GFM.located(source)
            #expect(document == GitHub.GFM.document(source))
            #expect(document.extents.count == document.nodes.count)
            #expect(CommonMark.Extent.isOrdered(document.located.extents, in: nil))
        }
    }

    @Test
    func `a table gives its rows, its cells and their inlines`() throws {
        let source = "> x\n> | a | *b* |\n> | - | - |\n> | c\\|`d` | ~~e~~ |\n> | f\n"
        let document = GitHub.GFM.located(source)
        #expect(Self.texts(document.extents, source).suffix(1) == ["| a | *b* |\n> | - | - |\n> | c\\|`d` | ~~e~~ |\n> | f"])
        let rows = try #require(document.extents.last).children
        #expect(Self.texts(rows, source) == ["| a | *b* |", "| c\\|`d` | ~~e~~ |", "| f"])
        #expect(rows.map { Self.texts($0.children, source) } == [["a", "*b*"], ["c\\|`d`", "~~e~~"], ["f", ""]])
        #expect(Self.texts(rows[0].children[1].children, source) == ["*b*"])
        #expect(Self.texts(rows[1].children[0].children, source) == ["c\\|", "`d`"])
        #expect(Self.texts(rows[1].children[1].children, source) == ["~~e~~"])
        #expect(Self.texts(rows[1].children[1].children[0].children, source) == ["e"])
    }

    @Test
    func `a strikethrough holds its tildes and gives its content`() throws {
        let source = "a ~~b *c*~~"
        let struck = try #require(GitHub.GFM.located(source).extents.last)
        #expect(struck.text(in: source) == "~~b *c*~~")
        #expect(Self.texts(struck.children, source) == ["b ", "*c*"])
    }

    @Test
    func `a task marker is its three bytes`() {
        let source = "- [x] a\n"
        #expect(Self.texts(GitHub.GFM.located(source).extents, source) == ["- [x] a", "- [x] a", "[x]", "a", "a"])
    }

    @Test
    func `an autolink stands where its text does`() throws {
        let source = "\\* www.a.org b ~~*www.c.org*~~\n\n| www.d.org |\n| - |\n"
        let extents = GitHub.GFM.located(source).extents
        #expect(
            Self.texts(Array(extents.prefix(6)), source)
                == ["\\* www.a.org b ~~*www.c.org*~~", "\\* ", "www.a.org", "www.a.org", " b ", "~~*www.c.org*~~"]
        )
        let link = try #require(extents[5].children.first?.children.first)
        #expect(link.text(in: source) == "www.c.org")
        #expect(Self.texts(link.children, source) == ["www.c.org"])
        let cell = try #require(extents.last?.children.first?.children.first)
        #expect(Self.texts(cell.children, source) == ["www.d.org"])
    }

    @Test
    func `a link in text whose range lies outside the source takes that range`() throws {
        struct Outside: CommonMark.Extension.Start {
            let table: CommonMark.Located<CommonMark.Block>

            func open(
                _ line: CommonMark.Extension.Line,
                after paragraph: CommonMark.Extension.Line,
                in place: CommonMark.Extension.Place
            ) -> CommonMark.Extension.Match<Bool>? { .init(state: true, content: .none) }

            func read(_ line: CommonMark.Extension.Line, into state: inout Bool) -> CommonMark.Extension.Content { .none }

            func finish(
                _ state: Bool,
                blocks: CommonMark.Located<[CommonMark.Block]>,
                inlines: (CommonMark.Extension.Passage) -> CommonMark.Located<[CommonMark.Inline]>
            ) -> CommonMark.Located<CommonMark.Block> { table }
        }
        let range = try Text.Range(start: 90, end: 97)
        let row = GitHub.GFM.Table.Row(cells: [[.text("www.a.b")], [.text("www.c.d")]])
        let cell = CommonMark.Extent(range, children: [CommonMark.Extent(range)])
        let block = CommonMark.Block.extension(GitHub.GFM.Table(alignments: [nil, nil], head: row, rows: [row]))
        var parser = GitHub.GFM.parser
        parser.starts = [Outside(table: CommonMark.Located(block, extents: [CommonMark.Extent(range, children: [cell])]))]
        let document = GitHub.GFM.located("a", parser: parser)
        let rows = try #require(document.extents.first).children
        #expect(rows == [CommonMark.Extent(range, children: [CommonMark.Extent(range, children: [CommonMark.Extent(range, children: [CommonMark.Extent(range)])])])])
    }
}
