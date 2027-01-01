import CommonMark
import GitHub_GFM
import Testing

@Suite
struct `Specification Tests` {
    @Test(arguments: Specification.examples)
    func `renders the example of GFM 0.29`(_ example: Example) {
        #expect(HTML.serialized(GitHub.GFM.document(example.markdown).blocks) == example.html)
    }

    @Test
    func `every example of GFM 0.29 renders as given with the extension it names`() async throws {
        let examples = Specification.Document.examples(of: try await Specification.Document.text())
        var named: [String: Int] = [:]
        var differences: [Int] = []
        for example in examples {
            if let applied = example.applied { named[applied, default: 0] += 1 }
            if Specification.rendered(example) != example.html {
                differences.append(example.number)
            }
        }
        #expect(differences == [])
        #expect(examples.count == 672)
        #expect(named == ["autolink": 11, "disabled": 2, "strikethrough": 2, "table": 8, "tagfilter": 1])
    }
}
