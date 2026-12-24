import CommonMark
import GitHub_GFM
import Testing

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
}
