#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import CommonMark
    import GitHub_GFM
    import Testing

    extension Allocations {
        // CEILING: An inline holds its extension node in storage of its own.
        @Test
        func `GitHub.GFM.Strikethrough.Delimiter.node(_:characters:) gives the strikethrough`() {
            Self.record("GitHub.GFM.Strikethrough.Delimiter.node(_:characters:)", expected: 1) {
                Benchmark.consume(GitHub.GFM.Strikethrough.Delimiter().node([], characters: 1))
            }
        }

        // CEILING: The document keeps its nodes in an array.
        @Test
        func `GitHub.GFM.document(_:parser:) gives the nodes the parser made when no text holds a link`() {
            Self.record("GitHub.GFM.document(_:parser:)", expected: 1) {
                Benchmark.consume(GitHub.GFM.document("a"))
            }
        }
    }
#endif
