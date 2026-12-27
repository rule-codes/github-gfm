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
}
