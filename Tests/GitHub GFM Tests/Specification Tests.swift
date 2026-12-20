import CommonMark
import GitHub_GFM
import Testing

@Suite
struct `Specification Tests` {
    @Test(arguments: Specification.examples)
    func `renders the example of GFM 0.29`(_ example: Example) {
        #expect(HTML.serialized(GitHub.GFM.document(example.markdown).blocks) == example.html)
    }
}
