import GitHub_GFM
import Testing

@Suite
struct `GitHub.GFM.filtered Tests` {
    @Test(arguments: ["title", "textarea", "style", "xmp", "iframe", "noembed", "noframes", "script", "plaintext"])
    func `escapes the opening and closing tags the specification disallows`(_ name: String) {
        #expect(GitHub.GFM.filtered(html: "<\(name)></\(name)>") == "&lt;\(name)>&lt;/\(name)>")
    }

    @Test(arguments: ["<SCRIPT src=x>", "<ScRiPt\n>", "<script/x>", "<script"])
    func `finds the tag in any case and however it ends`(_ html: String) {
        #expect(GitHub.GFM.filtered(html: html).hasPrefix("&lt;"))
    }

    @Test(arguments: ["<strong>", "<scripts>", "<styled>", "a < b", "<", "</", "é <em>ë</em>"])
    func `leaves other text as it is`(_ html: String) {
        #expect(GitHub.GFM.filtered(html: html) == html)
    }
}
