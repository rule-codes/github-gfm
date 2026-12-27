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
    func `every example of GFM 0.29 renders as given, or is listed as a difference`() async throws {
        let examples = Specification.Document.examples(of: try await Specification.Document.text())
        var differences: Set<Int> = []
        for example in examples where HTML.serialized(GitHub.GFM.document(example.markdown).blocks) != example.html {
            differences.insert(example.number)
        }
        let listed = Specification.differences.values.flatMap { $0 }
        #expect(listed.count == Set(listed).count)
        #expect(differences.subtracting(listed) == [])
        #expect(Set(listed).subtracting(differences) == [])
        #expect(Set(Specification.differences.keys) == Set(Specification.Reason.allCases))
        #expect(examples.count == 672)
    }
}
