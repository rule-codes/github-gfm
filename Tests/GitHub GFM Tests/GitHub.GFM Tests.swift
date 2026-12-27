import ASCII
import CommonMark
import GitHub_GFM
import Testing

@Suite
struct `GitHub.GFM Tests` {
    static func html(_ markdown: String) -> String {
        HTML.serialized(GitHub.GFM.document(markdown).blocks)
    }

    @Test
    func `a delimiter row of hyphens only stays a setext underline`() {
        #expect(Self.html("abc\n---\n") == "<h2>abc</h2>\n")
    }

    @Test
    func `a table takes the last line of a paragraph`() {
        #expect(
            Self.html("intro\na | b\n- | -\n1 | 2\n")
                == "<p>intro</p>\n<table>\n<thead>\n<tr>\n<th>a</th>\n<th>b</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n<td>1</td>\n<td>2</td>\n</tr>\n</tbody>\n</table>\n"
        )
    }

    @Test
    func `a cell holds strikethrough and autolinks`() {
        #expect(
            Self.html("| a |\n| - |\n| ~~x~~ www.a.org |\n")
                == "<table>\n<thead>\n<tr>\n<th>a</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n<td><del>x</del> <a href=\"http://www.a.org\">www.a.org</a></td>\n</tr>\n</tbody>\n</table>\n"
        )
    }

    @Test
    func `a task marker counts only at the start of an item`() {
        #expect(Self.html("- foo\n\n  [ ] bar\n") == "<ul>\n<li>\n<p>foo</p>\n<p>[ ] bar</p>\n</li>\n</ul>\n")
        #expect(Self.html("[x] foo\n") == "<p>[x] foo</p>\n")
        #expect(Self.html("- [x]foo\n") == "<ul>\n<li>[x]foo</li>\n</ul>\n")
    }

    @Test
    func `the plain text of a strikethrough is the text it strikes`() {
        #expect(GitHub.GFM.Strikethrough(content: [.text("struck "), .emphasis([.text("out")])]).plainText == "struck out")
    }

    @Test
    func `a task takes no further line`() {
        var task = GitHub.GFM.Task(isChecked: true)
        let line: [Byte] = [.ascii.x]
        #expect(GitHub.GFM.Task.Start().read(CommonMark.Extension.Line(line.span), into: &task) == .none)
        #expect(task.isChecked)
    }

    @Test
    func `a task item continues lazily`() {
        #expect(
            Self.html("- [X] foo\nbar\n")
                == "<ul>\n<li><input checked=\"\" disabled=\"\" type=\"checkbox\"> foo\nbar</li>\n</ul>\n"
        )
    }

    @Test
    func `a loose task item holds its marker in its paragraph`() {
        #expect(
            Self.html("- [ ] foo\n\n- [x] bar\n")
                == "<ul>\n<li>\n<p><input disabled=\"\" type=\"checkbox\"> foo</p>\n</li>\n<li>\n<p><input checked=\"\" disabled=\"\" type=\"checkbox\"> bar</p>\n</li>\n</ul>\n"
        )
    }

    @Test
    func `strikethrough pairs runs of one or two tildes of the same length`() {
        #expect(Self.html("~a~ ~~b~~ ~c~~ ~~~d~~~\n") == "<p><del>a</del> <del>b</del> ~c~~ ~~~d~~~</p>\n")
    }

    @Test
    func `text inside a link is not autolinked`() {
        #expect(Self.html("[www.a.org](/x)\n") == "<p><a href=\"/x\">www.a.org</a></p>\n")
    }

    @Test
    func `an autolink needs a boundary before it`() {
        #expect(Self.html("xwww.a.org (www.b.org)\n") == "<p>xwww.a.org (<a href=\"http://www.b.org\">www.b.org</a>)</p>\n")
    }

    @Test
    func `an underscore in the last two segments of a domain is no autolink`() {
        #expect(Self.html("www.a_b.org www.a_b.c.org\n") == "<p>www.a_b.org <a href=\"http://www.a_b.c.org\">www.a_b.c.org</a></p>\n")
    }

    @Test
    func `inlines on their own are autolinked`() {
        let linked = GitHub.GFM.autolinked([CommonMark.Inline.text("see www.a.org")])
        #expect(linked.count == 2)
        #expect(linked != [.text("see www.a.org")])
    }

    static func linked(_ text: String) -> [String] {
        GitHub.GFM.autolinked([CommonMark.Inline.text(text)]).map { inline in
            guard case .link(let link) = inline else { return [inline].plainText }
            return "<" + link.destination + ">"
        }
    }

    @Test(arguments: [
        ("http://.", ["http://."]),
        ("www.a.org/;", ["<http://www.a.org/>", ";"]),
        ("www.a.org/&amp;", ["<http://www.a.org/>", "&amp;"]),
        ("www.a.org/&;", ["<http://www.a.org/&>", ";"]),
        ("www.a.org/b?!.,:*_~", ["<http://www.a.org/b>", "?!.,:*_~"]),
        ("www.a.org/(b))", ["<http://www.a.org/(b)>", ")"]),
        ("www.a.org/(b)", ["<http://www.a.org/(b)>"]),
        ("www.a.org/b<c", ["<http://www.a.org/b>", "<c"]),
        ("*www.a.org b", ["*", "<http://www.a.org>", " b"]),
        ("_www.a.org", ["_", "<http://www.a.org>"]),
        ("~www.a.org", ["~", "<http://www.a.org>"]),
        ("(www.a.org", ["(", "<http://www.a.org>"]),
        ("ww www wwwa.org", ["ww www wwwa.org"]),
        ("www.a-b.\u{E9}.org", ["<http://www.a-b.\u{E9}.org>"]),
        ("http://a.org https://a.org ftp://a.org", ["<http://a.org>", " ", "<https://a.org>", " ", "<ftp://a.org>"]),
        ("http://a https://b_c.d www.a.b_c", ["http://a https://b_c.d www.a.b_c"]),
    ])
    func `a web address is linked up to the punctuation after it`(_ text: String, _ expected: [String]) {
        #expect(Self.linked(text) == expected)
    }

    @Test(arguments: [
        ("a@b.c", ["<mailto:a@b.c>"]),
        ("a.b-c_d+e@f-g.h_i.j x", ["<mailto:a.b-c_d+e@f-g.h_i.j>", " x"]),
        ("@b.c", ["@b.c"]),
        ("a@b", ["a@b"]),
        ("a@", ["a@"]),
        ("a@b.", ["a@b."]),
        ("a@b.c.", ["<mailto:a@b.c>", "."]),
        ("a@b.c-", ["a@b.c-"]),
        ("a@b.c_", ["a@b.c_"]),
        ("a@b.c d@e.f", ["<mailto:a@b.c>", " ", "<mailto:d@e.f>"]),
        ("a@b.c@d.e", ["<mailto:a@b.c>", "@d.e"]),
    ])
    func `an email address is linked where its domain has a period and ends in a letter or digit`(_ text: String, _ expected: [String]) {
        #expect(Self.linked(text) == expected)
    }

    @Test
    func `an address is linked inside every container and not inside a link or an image`() {
        #expect(Self.html("# www.a.b\n") == "<h1><a href=\"http://www.a.b\">www.a.b</a></h1>\n")
        #expect(
            Self.html("> 3. *www.a.b* **www.c.d**\n")
                == "<blockquote>\n<ol start=\"3\">\n<li><em><a href=\"http://www.a.b\">www.a.b</a></em> <strong><a href=\"http://www.c.d\">www.c.d</a></strong></li>\n</ol>\n</blockquote>\n"
        )
        #expect(
            Self.html("[*www.a.b*](/x \"t\") ![www.a.b](/y) www.c.d\n")
                == "<p><a href=\"/x\" title=\"t\"><em>www.a.b</em></a> <img src=\"/y\" alt=\"www.a.b\" /> <a href=\"http://www.c.d\">www.c.d</a></p>\n"
        )
    }

    @Test
    func `inlines on their own are linked inside emphasis and strikethrough and not inside a link`() {
        let address = [CommonMark.Inline.text("www.a.b")]
        let link = [CommonMark.Inline.link(.init(destination: "http://www.a.b", title: nil, content: address))]
        let inlines: [CommonMark.Inline] = [
            .emphasis(address), .strong(address), .extension(GitHub.GFM.Strikethrough(content: address)), .code("www.a.b"),
            .link(.init(destination: "/x", title: nil, content: address)), .text("a"),
        ]
        #expect(
            GitHub.GFM.autolinked(inlines) == [
                .emphasis(link), .strong(link), .extension(GitHub.GFM.Strikethrough(content: link)), .code("www.a.b"),
                .link(.init(destination: "/x", title: nil, content: address)), .text("a"),
            ]
        )
    }

    @Test
    func `a container whose end lies outside the nodes ends with them`() {
        let nodes: [CommonMark.Node] = [.paragraph(end: 9), .text("www.a.b")]
        #expect(
            GitHub.GFM.autolinked(nodes) == [.paragraph(end: 3), .link(destination: "http://www.a.b", title: nil, end: 3), .text("www.a.b")]
        )
    }

    @Test
    func `only a space, a tab, an x or an X stands between the brackets of a task`() {
        #expect(Self.html("- [y] a\n") == "<ul>\n<li>[y] a</li>\n</ul>\n")
        #expect(Self.html("- [x a\n") == "<ul>\n<li>[x a</li>\n</ul>\n")
        #expect(Self.html("- (x] a\n") == "<ul>\n<li>(x] a</li>\n</ul>\n")
        #expect(Self.html("- [\t] a\n") == "<ul>\n<li><input disabled=\"\" type=\"checkbox\"> a</li>\n</ul>\n")
    }

    static func table(_ markdown: String) -> GitHub.GFM.Table? {
        guard case .extension(let table as GitHub.GFM.Table) = GitHub.GFM.document(markdown).blocks.first else { return nil }
        return table
    }

    static func cells(_ row: GitHub.GFM.Table.Row?) -> [String]? {
        row?.cells.map(\.plainText)
    }

    @Test
    func `the delimiter row gives the alignment of each column`() {
        #expect(Self.table("a|b|c|d\n:-|:-:|-:|-\n")?.alignments == [.left, .center, .right, nil])
        #expect(Self.table("a\n:\n") == nil)
        #expect(Self.table("a\n::\n") == nil)
        #expect(Self.table("a\n:-x\n") == nil)
        #expect(Self.table("a|b\n-|\n") == nil)
        #expect(Self.table("a|b\n-||-\n") == nil)
    }

    @Test
    func `cells are parted by pipes that no backslash escapes, and trimmed`() {
        #expect(Self.cells(Self.table("| a \t|b|\n|-|-|\n")?.head) == ["a", "b"])
        #expect(Self.cells(Self.table("a \\| b | c\\\\ |\n-|-\n")?.head) == ["a | b", "c\\"])
        let rows = Self.table("a|b\n-|-\nc\nd|e|f\n||\n|\ng\\\n")?.rows
        #expect(rows?.map { Self.cells($0) } == [["c", ""], ["d", "e"], ["", ""], ["", ""], ["g\\", ""]])
    }

    @Test
    func `strikethrough pairs one or two tildes and is given by its delimiter`() {
        let delimiter = GitHub.GFM.Strikethrough.Delimiter()
        #expect([1, 2, 3].map { delimiter.accepts(run: $0) } == [true, true, false])
        #expect(delimiter.pairs(opener: 2, closer: 2) == 2)
        #expect(delimiter.pairs(opener: 1, closer: 2) == nil)
    }
}
